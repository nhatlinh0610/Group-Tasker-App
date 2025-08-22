import '../../index.dart';

class TaskTimelineWidget extends StatelessWidget {
  final List<Task> tasks;
  final bool isDarkMode;
  final EdgeInsetsGeometry? padding;
  final double? itemSpacing;

  const TaskTimelineWidget({
    super.key,
    required this.tasks,
    required this.isDarkMode,
    this.padding,
    this.itemSpacing = 8.0,
  });

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) {
      return Center(
        child: Text(
          'Không có công việc nào',
          style: TextStyle(color: isDarkMode ? Colors.grey[400] : Colors.grey[600], fontSize: 14),
        ),
      );
    }

    return Padding(
      padding: padding ?? const EdgeInsets.all(16.0),
      child: Column(
        children: List.generate(tasks.length, (index) {
          final task = tasks[index];
          final isLast = index == tasks.length - 1;
          return TaskTimelineItem(task: task, isDarkMode: isDarkMode, isLast: isLast, itemSpacing: itemSpacing!);
        }),
      ),
    );
  }
}

class TaskTimelineItem extends StatelessWidget {
  final Task task;
  final bool isDarkMode;
  final bool isLast;
  final double itemSpacing;

  const TaskTimelineItem({
    super.key,
    required this.task,
    required this.isDarkMode,
    required this.isLast,
    required this.itemSpacing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [_buildTimelineIndicator(), const SizedBox(width: 8), Expanded(child: _buildTaskCard(context))],
    );
  }

  Widget _buildTimelineIndicator() {
    final statusColor = _getStatusColor(task.status.name);
    return Column(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: statusColor.withAlpha(20),
            border: Border.all(color: statusColor, width: 2),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
            ),
          ),
        ),
        // Timeline connecting line
        if (!isLast)
          Container(
            width: 2,
            height: itemSpacing + 100,
            decoration: BoxDecoration(
              color: isDarkMode ? Colors.grey.withAlpha(30) : Colors.grey.withAlpha(50),
              borderRadius: BorderRadius.circular(1),
            ),
          ),
      ],
    );
  }

  Widget _buildTaskCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDarkMode ? primaryPurple.withAlpha(30) : accentColor.withAlpha(30),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.grey.withAlpha(10), spreadRadius: 1, blurRadius: 3, offset: const Offset(0, 2)),
        ],
        border: Border.all(color: _getStatusColor(task.status.name).withAlpha(30), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Mô tả task
          if (task.description.isNotEmpty) ...[
            Text(
              task.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 10, color: isDarkMode ? Colors.grey[300] : Colors.grey[600], height: 1.4),
            ),
            const SizedBox(height: 12),
          ],
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [_buildDeadlineInfo(), _buildStatusBadge()]),
        ],
      ),
    );
  }

  Widget _buildProgressBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _getStatusColor(task.status.name).withAlpha(20),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '${task.progress}%',
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: _getStatusColor(task.status.name)),
      ),
    );
  }

  Widget _buildDeadlineInfo() {
    final isOverdue = task.deadline.isBefore(DateTime.now()) && task.status.name.toLowerCase() != 'completed';
    return Row(
      children: [
        Icon(
          Icons.schedule,
          size: 12,
          color: isOverdue ? Colors.red : (isDarkMode ? Colors.grey[400] : Colors.grey[500]),
        ),
        const SizedBox(width: 4),
        Text(
          '${task.deadline.day}/${task.deadline.month}/${task.deadline.year}',
          style: TextStyle(
            fontSize: 10,
            color: isOverdue ? Colors.red : (isDarkMode ? Colors.grey[400] : Colors.grey[500]),
            fontWeight: isOverdue ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _getStatusColor(task.status.name).withAlpha(20),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _getStatusColor(task.status.name).withAlpha(50), width: 1),
      ),
      child: Text(
        _getStatusText(task.status.name),
        style: TextStyle(fontSize: 10, color: _getStatusColor(task.status.name), fontWeight: FontWeight.w600),
      ),
    );
  }

  // Hàm hỗ trợ để lấy màu theo trạng thái
  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'in_progress':
        return Colors.orange;
      default:
        return Colors.orange;
    }
  }

  // Hàm hỗ trợ để chuyển đổi text trạng thái
  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return 'Hoàn thành';
      case 'in_progress':
        return 'Đang thực hiện';
      default:
        return status;
    }
  }
}
