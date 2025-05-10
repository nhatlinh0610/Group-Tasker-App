import '/index.dart';

class ErrorState extends StatelessWidget {
  final String error;
  final String title;
  final IconData icon;
  final Color iconColor;
  final VoidCallback? onRetry;

  const ErrorState({
    Key? key,
    required this.error,
    this.title = 'Đã xảy ra lỗi',
    this.icon = Icons.error_outline,
    this.iconColor = Colors.redAccent,
    this.onRetry,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 60, color: iconColor),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Thử lại'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Widget hiển thị khi không có kết nối mạng
class NetworkErrorState extends StatelessWidget {
  final VoidCallback? onRetry;

  const NetworkErrorState({Key? key, this.onRetry}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ErrorState(
      title: 'Không có kết nối mạng',
      error: 'Vui lòng kiểm tra kết nối internet và thử lại',
      icon: Icons.wifi_off,
      iconColor: Colors.grey,
      onRetry: onRetry,
    );
  }
}

/// Widget hiển thị khi không có quyền truy cập
class PermissionErrorState extends StatelessWidget {
  final VoidCallback? onRetry;

  const PermissionErrorState({Key? key, this.onRetry}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ErrorState(
      title: 'Không có quyền truy cập',
      error: 'Bạn không có quyền truy cập vào nội dung này',
      icon: Icons.lock_outline,
      iconColor: Colors.orangeAccent,
      onRetry: onRetry,
    );
  }
}
