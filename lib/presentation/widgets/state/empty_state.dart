import '/index.dart';

class EmptyState extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final VoidCallback? onAction;
  final String? actionLabel;

  const EmptyState({
    Key? key,
    required this.title,
    this.subtitle = '',
    this.icon = Icons.inbox_outlined,
    this.iconColor = Colors.grey,
    this.onAction,
    this.actionLabel,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 72, color: iconColor),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            if (subtitle.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: const TextStyle(color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ],
            if (onAction != null && actionLabel != null) ...[
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: onAction,
                child: Text(actionLabel!),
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

/// Widget hiển thị khi không có dữ liệu
class NoDataState extends StatelessWidget {
  final VoidCallback? onAction;
  final String? actionLabel;
  final Color iconColor;

  const NoDataState({
    Key? key,
    this.onAction,
    this.actionLabel,
    this.iconColor = Colors.grey,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      title: 'Không có dữ liệu',
      subtitle: 'Không tìm thấy dữ liệu nào',
      icon: Icons.no_sim,
      iconColor: iconColor,
      onAction: onAction,
      actionLabel: actionLabel,
    );
  }
}

/// Widget hiển thị khi tìm kiếm không có kết quả
class NoResultsState extends StatelessWidget {
  final VoidCallback? onAction;
  final String? actionLabel;
  final Color iconColor;

  const NoResultsState({
    Key? key,
    this.onAction,
    this.actionLabel,
    this.iconColor = Colors.grey,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      title: 'Không tìm thấy kết quả',
      subtitle: 'Thử tìm kiếm với từ khóa khác',
      icon: Icons.search_off,
      iconColor: iconColor,
      onAction: onAction,
      actionLabel: actionLabel,
    );
  }
}

/// Widget hiển thị khi chưa có yêu cầu
class NoRequestsState extends StatelessWidget {
  final VoidCallback? onAction;
  final String? actionLabel;
  final Color iconColor;

  const NoRequestsState({
    Key? key,
    this.onAction,
    this.actionLabel,
    this.iconColor = Colors.purple,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      title: 'Không có yêu cầu',
      subtitle: 'Các yêu cầu mới sẽ xuất hiện ở đây',
      icon: Icons.inbox_outlined,
      iconColor: iconColor.withOpacity(0.7),
      onAction: onAction,
      actionLabel: actionLabel,
    );
  }
}
