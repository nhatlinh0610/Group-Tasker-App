class Staff {
  final String id;
  final String name;
  final StaffRole role; // Chuyển từ optional sang required với giá trị mặc định
  final String email;
  final String? avatarUrl;

  Staff({
    required this.id,
    required this.name,
    StaffRole? role, // Optional khi khởi tạo
    required this.email,
    this.avatarUrl,
  }) : this.role =
           role ?? StaffRole.teamMember; // Mặc định là teamMember nếu null

  // Chuyển đổi từ JSON sang đối tượng Staff
  factory Staff.fromJson(Map<String, dynamic> json) {
    return Staff(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Không có tên',
      role:
          json['role'] != null
              ? StaffRoleExtension.fromFirestoreString(json['role'] as String)
              : null,
      email: json['email'] as String? ?? '',
      avatarUrl: json['avatarUrl'] as String?,
    );
  }

  // Chuyển đối tượng Staff thành JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'role': role.firestoreValue,
      'email': email,
      'avatarUrl': avatarUrl,
    };
  }

  // Phương thức kiểm tra xem người dùng có phải là quản lý không
  bool isManager() {
    return role == StaffRole.projectManager;
  }

  // Phương thức kiểm tra xem người dùng có quyền phê duyệt không
  bool canApproveRequests() {
    return role == StaffRole.projectManager || role == StaffRole.teamLead;
  }

  // Phương thức kiểm tra xem người dùng có quyền quản lý dự án không
  bool canManageProject() {
    return role == StaffRole.projectManager;
  }

  // Tạo bản sao với thuộc tính đã cập nhật
  Staff copyWith({
    String? id,
    String? name,
    StaffRole? role,
    String? email,
    String? avatarUrl,
  }) {
    return Staff(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }

  @override
  String toString() {
    return 'Staff{id: $id, name: $name, role: $role, email: $email, avatarUrl: $avatarUrl}';
  }
}

// Enum cho vai trò nhân viên
enum StaffRole {
  projectManager, // Quản lý dự án
  teamLead, // Trưởng nhóm
  teamMember, // Thành viên
}

// Hàm mở rộng để chuyển đổi enum
extension StaffRoleExtension on StaffRole {
  // Tên hiển thị (tiếng Việt) cho giao diện người dùng
  String get displayName {
    switch (this) {
      case StaffRole.projectManager:
        return 'Quản lý dự án';
      case StaffRole.teamLead:
        return 'Trưởng nhóm';
      case StaffRole.teamMember:
        return 'Thành viên';
    }
  }

  // Giá trị lưu trong Firestore (tiếng Anh, khớp với rules)
  String get firestoreValue {
    switch (this) {
      case StaffRole.projectManager:
        return 'projectManager';
      case StaffRole.teamLead:
        return 'teamLead';
      case StaffRole.teamMember:
        return 'teamMember';
    }
  }

  // Chuyển đổi từ chuỗi Firestore sang enum
  static StaffRole fromFirestoreString(String value) {
    // Sửa lại để khớp chính xác với các giá trị trả về từ firestoreValue
    switch (value) {
      case 'projectManager':
        return StaffRole.projectManager;
      case 'teamLead':
        return StaffRole.teamLead;
      case 'teamMember':
        return StaffRole.teamMember;
      case 'supervisor':
      default:
        print('Vai trò không hợp lệ: $value, sử dụng mặc định: teamMember');
        return StaffRole.teamMember;
    }
  }

  // Thêm phương thức để lấy quyền dựa trên vai trò
  bool get canApproveJoinRequests {
    return this == StaffRole.projectManager || this == StaffRole.teamLead;
  }

  // Thêm phương thức để lấy mức độ quyền hạn (hữu ích cho so sánh)
  int get permissionLevel {
    switch (this) {
      case StaffRole.projectManager:
        return 100;
      case StaffRole.teamLead:
        return 80;
      case StaffRole.teamMember:
        return 30;
    }
  }
}
