abstract class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;

  const AppException(this.message, {this.code, this.originalError});

  @override
  String toString() => 'AppException: $message';
  static const authRequired = AuthException('Chưa đăng nhập');
  static const conflict = AuthException('Người dùng đã tồn tại trong dự án này');

  static NotFoundException notFound(String item) => NotFoundException('Không tìm thấy $item');

  static PermissionException insufficientPermission(String action) =>
      PermissionException('Không có quyền $action');
}

/// Exception cho các lỗi xác thực
class AuthException extends AppException {
  const AuthException(super.message, {super.code, super.originalError});

  @override
  String toString() => 'AuthException: $message';
}

/// Exception cho các lỗi network
class NetworkException extends AppException {
  const NetworkException(super.message, {super.code, super.originalError});

  @override
  String toString() => 'NetworkException: $message';
}

/// Exception cho các lỗi không xác định
class UnknownException extends AppException {
  const UnknownException(super.message, {super.code, super.originalError});

  @override
  String toString() => 'UnknownException: $message';
}

/// Exception cho các lỗi validation
class ValidationException extends AppException {
  const ValidationException(super.message, {super.code, super.originalError});

  @override
  String toString() => 'ValidationException: $message';
}

/// Exception cho các lỗi permission
class PermissionException extends AppException {
  const PermissionException(super.message, {super.code, super.originalError});

  @override
  String toString() => 'PermissionException: $message';
}

/// Exception cho các lỗi không tìm thấy dữ liệu
class NotFoundException extends AppException {
  const NotFoundException(super.message, {super.code, super.originalError});

  @override
  String toString() => 'NotFoundException: $message';
}

class FirebaseServiceException extends AppException {
  const FirebaseServiceException(super.message, {super.code, super.originalError});

  @override
  String toString() => 'FirebaseServiceException: $message';
}
