import 'package:flutter/material.dart';

class DialogUtils {
  // Hàm hiển thị hộp thoại xác nhận chung
  static Future<bool> showConfirmationDialog({
    required BuildContext context,
    required String title,
    required String content,
    String cancelText = 'Hủy',
    String confirmText = 'Xác nhận',
    Color? confirmColor,
  }) async {
    return await showDialog<bool>(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text(title),
              content: Text(content),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text(cancelText),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: Text(
                    confirmText,
                    style: TextStyle(color: confirmColor ?? Colors.red),
                  ),
                ),
              ],
            );
          },
        ) ??
        false; // Trả về false nếu dialog bị đóng theo cách khác
  }

  // Hàm cụ thể cho xác nhận xóa
  static Future<bool> showDeleteConfirmation({
    required BuildContext context,
    required String itemName,
  }) {
    return showConfirmationDialog(
      context: context,
      title: 'Xác nhận xóa',
      content: 'Bạn có chắc chắn muốn xóa "$itemName" không?',
      confirmText: 'Xóa',
      confirmColor: Colors.red,
    );
  }
}
