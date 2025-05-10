import '../../../../../index.dart';

Widget buildTaskItem(Task task, BuildContext context) {
  final theme = Theme.of(context);
  return Container(
    width: MediaQuery.of(context).size.width * 0.7,
    height: 100,
    margin: const EdgeInsets.symmetric(vertical: 4),
    decoration: BoxDecoration(
      color: theme.colorScheme.primaryContainer,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withOpacity(0.1),
          spreadRadius: 1,
          blurRadius: 2,
          offset: const Offset(0, 1),
        ),
      ],
    ),
    padding: const EdgeInsets.all(8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          task.name,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 4),
        Text(
          task.description,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Hạn: ${task.deadline.day}/${task.deadline.month}/${task.deadline.year}',
              style: const TextStyle(fontSize: 12),
            ),
            Text(
              '${task.progress}% - ${task.status.name}',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ],
    ),
  );
}

Color _getStatusColor(TaskStatus status) {
  switch (status) {
    case TaskStatus.notStarted:
      return Colors.grey;
    case TaskStatus.inProgress:
      return Colors.blue;
    case TaskStatus.underReview:
      return Colors.orange;
    case TaskStatus.completed:
      return Colors.green;
    case TaskStatus.canceled:
      return Colors.red;
    default:
      return Colors.grey;
  }
}
