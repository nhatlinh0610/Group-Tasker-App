import '../../../index.dart';

class Messages {
  final String id;
  final String text;
  final String senderId;
  final DateTime timestamp;
  final String groupId; // ✅ Thêm groupId
  final String? fileUrl;
  final DateTime? lastEdited;

  Messages({
    required this.id,
    required this.text,
    required this.senderId,
    required this.timestamp,
    required this.groupId, // ✅ required groupId
    this.lastEdited,
    this.fileUrl,
  });

  factory Messages.fromJson(Map<String, dynamic> json) {
    // Xử lý timestamp có thể là Firestore Timestamp, String ISO hoặc int milliseconds
    DateTime parseTimestamp(dynamic ts) {
      if (ts == null) {
        throw Exception('timestamp không được null');
      } else if (ts is Timestamp) {
        return ts.toDate();
      } else if (ts is String) {
        return DateTime.parse(ts);
      } else if (ts is int) {
        return DateTime.fromMillisecondsSinceEpoch(ts);
      } else {
        throw Exception('Không hỗ trợ kiểu dữ liệu timestamp: ${ts.runtimeType}');
      }
    }

    // Xử lý lastEdited có thể null
    DateTime? parseLastEdited(dynamic le) {
      if (le == null) return null;
      if (le is Timestamp) {
        return le.toDate();
      } else if (le is String) {
        return DateTime.tryParse(le);
      } else if (le is int) {
        return DateTime.fromMillisecondsSinceEpoch(le);
      } else {
        print('⚠️ [Message.fromJson] lastEdited có kiểu không hỗ trợ: ${le.runtimeType}');
        return null;
      }
    }

    return Messages(
      id: json['id'] as String? ?? '',
      text: json['text'] as String? ?? '',
      senderId: json['senderId'] as String? ?? '',
      timestamp: parseTimestamp(json['timestamp']),
      groupId: json['groupId'] as String? ?? '', // ✅ parse groupId từ json
      fileUrl: json['fileUrl'] as String?,
      lastEdited: parseLastEdited(json['lastEdited']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'senderId': senderId,
      'timestamp': timestamp.toIso8601String(),
      'groupId': groupId, // ✅ thêm groupId vào toJson
      'fileUrl': fileUrl,
      'lastEdited': lastEdited,
    };
  }
}

extension MessageExtension on Messages {
  Messages copyWith({
    String? id,
    String? text,
    DateTime? timestamp,
    DateTime? lastEdited,
    String? groupId, // ✅ thêm copy groupId
  }) {
    return Messages(
      id: id ?? this.id,
      text: text ?? this.text,
      senderId: senderId,
      timestamp: timestamp ?? this.timestamp,
      groupId: groupId ?? this.groupId, // ✅ copy groupId
      lastEdited: lastEdited ?? this.lastEdited,
      fileUrl: fileUrl,
    );
  }
}
