import 'package:flutter/material.dart';

class DialogHelper {
  // Hộp thoại xác nhận chung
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
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: (confirmColor ?? Colors.red).withAlpha(10),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.warning_rounded, color: confirmColor ?? Colors.red),
                  ),
                  const SizedBox(width: 12),
                  Text(title),
                ],
              ),
              content: Text(content),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text(cancelText, style: const TextStyle(fontSize: 15)),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    backgroundColor: confirmColor ?? Colors.red,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text(confirmText, style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
              ],
            );
          },
        ) ??
        false;
  }

  // Hàm tiện dụng cho xác nhận xóa
  static Future<bool> showDeleteConfirmation({
    required BuildContext context,
    required String itemDescription,
  }) {
    return showConfirmationDialog(
      context: context,
      title: 'Xác nhận xóa',
      content: 'Bạn có chắc chắn muốn xóa $itemDescription không?',
      confirmText: 'Xóa',
      confirmColor: const Color(0xFFFF416C),
    );
  }
}
