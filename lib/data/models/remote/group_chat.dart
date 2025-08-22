import '../../../index.dart';

class GroupChat {
  final String id;
  final String groupId; // giữ nguyên
  final String groupOwnerId; // thêm
  final DateTime createdAt;
  final List<Messages> messages;

  GroupChat({
    required this.id,
    required this.groupId,
    required this.groupOwnerId, // yêu cầu
    required this.createdAt,
    this.messages = const [],
  });

  factory GroupChat.fromJson(Map<String, dynamic> json) {
    return GroupChat(
      id: json['id'] as String? ?? '',
      groupId: json['groupId'] as String? ?? '',
      groupOwnerId: json['groupOwnerId'] as String? ?? '', // đọc thêm
      createdAt: DateTime.parse(json['createdAt'] as String),
      messages:
          (json['messages'] as List<dynamic>?)
              ?.map((e) => Messages.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'groupId': groupId,
      'groupOwnerId': groupOwnerId, // ghi thêm
      'createdAt': createdAt.toIso8601String(),
      'messages': messages.map((e) => e.toJson()).toList(),
    };
  }
}
