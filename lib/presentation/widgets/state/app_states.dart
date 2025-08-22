import '/index.dart';

/// Lớp tiện ích để hiển thị thông báo
class AppNotification {
  /// Hiển thị Snackbar thông báo
  static void showSnackBar(
    BuildContext context, {
    required String message,
    Color backgroundColor = Colors.black87,
    IconData? icon,
    Duration duration = const Duration(seconds: 2),
  }) {
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              if (icon != null) ...[
                Icon(icon, color: Colors.white, size: 20),
                const SizedBox(width: 12),
              ],
              Expanded(child: Text(message)),
            ],
          ),
          backgroundColor: backgroundColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          margin: const EdgeInsets.all(12),
          duration: duration,
        ),
      );
    } catch (e) {
      // Bỏ qua lỗi nếu ScaffoldMessenger không thể truy cập
      print('Lỗi khi hiển thị SnackBar: $e'); // Tùy chọn: để ghi log
    }
  }

  /// Hiển thị thông báo thành công
  static void showSuccess(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(seconds: 2),
  }) {
    showSnackBar(
      context,
      message: message,
      backgroundColor: Colors.green,
      icon: Icons.check_circle,
      duration: duration,
    );
  }

  /// Hiển thị thông báo lỗi
  static void showError(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(seconds: 2),
  }) {
    showSnackBar(
      context,
      message: message,
      backgroundColor: Colors.red,
      icon: Icons.error,
      duration: duration,
    );
  }

  /// Hiển thị thông báo cảnh báo
  static void showWarning(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(seconds: 2),
  }) {
    showSnackBar(
      context,
      message: message,
      backgroundColor: Colors.orange,
      icon: Icons.warning,
      duration: duration,
    );
  }

  /// Hiển thị thông báo thông tin
  static void showInfo(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(seconds: 2),
  }) {
    showSnackBar(
      context,
      message: message,
      backgroundColor: Colors.blue,
      icon: Icons.info,
      duration: duration,
    );
  }

  /// Phương thức chung để hiển thị thông báo
  static void _showNotification({
    required BuildContext context,
    required String message,
    required Color backgroundColor,
    required IconData icon,
  }) {
    // Lấy ScaffoldMessenger từ context
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    // Hủy thông báo hiện tại (nếu có) để tránh chồng chất
    scaffoldMessenger.hideCurrentSnackBar();

    // Hiển thị thông báo mới
    scaffoldMessenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(8),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
