import '../../../index.dart';

class GroupChat {
  final String id;
  final String projectId; // giữ nguyên
  final String projectOwnerId; // thêm
  final DateTime createdAt;
  final List<Message> messages;

  GroupChat({
    required this.id,
    required this.projectId,
    required this.projectOwnerId, // yêu cầu
    required this.createdAt,
    this.messages = const [],
  });

  factory GroupChat.fromJson(Map<String, dynamic> json) {
    return GroupChat(
      id: json['id'] as String? ?? '',
      projectId: json['projectId'] as String? ?? '',
      projectOwnerId: json['projectOwnerId'] as String? ?? '', // đọc thêm
      createdAt: DateTime.parse(json['createdAt'] as String),
      messages:
          (json['messages'] as List<dynamic>?)
              ?.map((e) => Message.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'projectId': projectId,
      'projectOwnerId': projectOwnerId, // ghi thêm
      'createdAt': createdAt.toIso8601String(),
      'messages': messages.map((e) => e.toJson()).toList(),
    };
  }
}
