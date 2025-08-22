class Users {
  final String id;
  final String displayName;
  final String email;
  final String avatar;
  final bool isOnline; // true = đang online, false = offline
  final DateTime? lastSeen; // lần cuối hoạt động
  final String status; // "online", "offline"
  final String fcmToken; // token FCM để gửi thông báo

  Users({
    required this.id,
    required this.displayName,
    required this.email,
    required this.avatar,
    this.isOnline = false,
    this.lastSeen,
    this.status = 'offline',
    this.fcmToken = '',
  });

  factory Users.fromJson(Map<String, dynamic> json) {
    return Users(
      id: json['id'] as String? ?? '',
      displayName: json['displayName'] as String? ?? 'Không có tên',
      email: json['email'] as String? ?? '',
      avatar: json['avatar'] as String? ?? '',
      isOnline: json['isOnline'] as bool? ?? false,
      lastSeen: json['lastSeen'] != null ? DateTime.tryParse(json['lastSeen'] as String) : null,
      status: json['status'] as String? ?? 'offline',
      fcmToken: json['fcmToken'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'displayName': displayName,
      'email': email,
      'avatar': avatar,
      'isOnline': isOnline,
      'lastSeen': lastSeen?.toIso8601String(),
      'status': status,
      'fcmToken': fcmToken,
    };
  }

  Users copyWith({
    String? id,
    String? name,
    String? email,
    String? avatarUrl,
    bool? isOnline,
    DateTime? lastSeen,
    String? status,
    String? fcmToken,
  }) {
    return Users(
      id: id ?? this.id,
      displayName: name ?? this.displayName,
      email: email ?? this.email,
      avatar: avatarUrl ?? this.avatar,
      isOnline: isOnline ?? this.isOnline,
      lastSeen: lastSeen ?? this.lastSeen,
      status: status ?? this.status,
      fcmToken: fcmToken ?? this.fcmToken,
    );
  }

  @override
  String toString() {
    return 'Users{id: $id, name: $displayName, email: $email, avatarUrl: $avatar, isOnline: $isOnline, lastSeen: $lastSeen, status: $status, fcmToken: $fcmToken}';
  }
}
