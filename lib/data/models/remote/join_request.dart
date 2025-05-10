import 'package:cloud_firestore/cloud_firestore.dart';

class JoinRequest {
  final String id;
  final String projectOwnerId;
  final String projectId;
  final String requestedBy;
  final String requestedName;
  final String? requestedAvatar;
  final String requestedEmail;
  final String role;
  final DateTime issuedAt;
  final DateTime expiresAt;
  final String nonce;
  final String status; // pending / approved / rejected
  final DateTime createdAt;
  final DateTime? updatedAt;

  JoinRequest({
    required this.id,
    required this.projectOwnerId,
    required this.projectId,
    required this.requestedBy,
    required this.requestedName,
    required this.requestedAvatar,
    required this.requestedEmail,
    required this.role,
    required this.issuedAt,
    required this.expiresAt,
    required this.nonce,
    required this.status,
    required this.createdAt,
    this.updatedAt,
  });

  factory JoinRequest.fromJson(Map<String, dynamic> json) => JoinRequest(
    id: json['id'] as String,
    projectOwnerId: json['projectOwnerId'] as String,
    projectId: json['projectId'] as String,
    requestedBy: json['requestedBy'] as String,
    role: json['role'] as String,
    issuedAt: (json['issuedAt'] as Timestamp).toDate(),
    expiresAt: (json['expiresAt'] as Timestamp).toDate(),
    nonce: json['nonce'] as String,
    status: json['status'] as String,
    createdAt: (json['createdAt'] as Timestamp).toDate(),
    updatedAt:
        json['updatedAt'] != null
            ? (json['updatedAt'] as Timestamp).toDate()
            : null,
    requestedName: json['requestedName'],
    requestedAvatar: json['requestedAvatar'],
    requestedEmail: json['requestedEmail'],
  );

  Map<String, dynamic> toJson() => {
    'projectOwnerId': projectOwnerId,
    'projectId': projectId,
    'requestedBy': requestedBy,
    'role': role,
    'issuedAt': Timestamp.fromDate(issuedAt),
    'expiresAt': Timestamp.fromDate(expiresAt),
    'nonce': nonce,
    'status': status,
    'createdAt': Timestamp.fromDate(createdAt),
    if (updatedAt != null) 'updatedAt': Timestamp.fromDate(updatedAt!),
  };
}
