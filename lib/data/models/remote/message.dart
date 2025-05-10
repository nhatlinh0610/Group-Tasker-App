import 'staff.dart';

class Message {
  final String text;
  final Staff sender;
  final DateTime timestamp;
  final String? fileUrl;

  Message({
    required this.text,
    required this.sender,
    required this.timestamp,
    this.fileUrl,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      text: json['text'] as String? ?? '',
      sender: Staff.fromJson(json['sender'] as Map<String, dynamic>),
      timestamp: DateTime.parse(json['timestamp'] as String),
      fileUrl: json['fileUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'sender': sender.toJson(),
      'timestamp': timestamp.toIso8601String(),
      'fileUrl': fileUrl,
    };
  }
}
