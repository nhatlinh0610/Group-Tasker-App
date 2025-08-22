import '../../../index.dart';

class ErrorDialog extends StatelessWidget {
  final String message;
  final VoidCallback? onClose;
  const ErrorDialog({super.key, required this.message, this.onClose});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      // backgroundColor: Theme.of(context).dialogBackgroundColor,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Text(
              message.isNotEmpty ? message : 'Lỗi',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                onClose?.call(); // gọi callback nếu có
              },
              child: const Text('Đóng'),
            ),
          ],
        ),
      ),
    );
  }
}

void showErrorDialog(BuildContext context, String message) {
  showDialog(context: context, builder: (_) => ErrorDialog(message: message));
}
