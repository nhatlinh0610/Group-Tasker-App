import '../../../../../index.dart';

class TaskDetailHeader extends StatelessWidget {
  final Phase phase;
  final List<Task> currentTasks;
  final bool isDarkMode;

  const TaskDetailHeader({
    super.key,
    required this.phase,
    required this.currentTasks,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    final totalProgress =
        currentTasks.isEmpty
            ? 0.0
            : currentTasks.fold(0, (int sum, task) => sum + task.progress) / currentTasks.length;

    return Container(
      decoration: BoxDecoration(
        gradient: isDarkMode ? AppGradients.avatarDarkMode : AppGradients.avatarLightMode,
      ),
      padding: kPaddingAll16,
      child: SafeArea(
        child: Column(
          children: [
            Row(
              children: [
                iconBack(context),
                const SizedBox(width: 20),
                Expanded(
                  child: Text(
                    phase.name,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Tiến độ tổng thể'),
                    Text(
                      '${totalProgress.toStringAsFixed(0)}%',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  borderRadius: borderRadiusGeometry8,
                  value: totalProgress / 100,
                  backgroundColor: Colors.white.withAlpha(20),
                  valueColor: AlwaysStoppedAnimation(
                    TaskDetailHelpers.getProgressColor(totalProgress),
                  ),
                  minHeight: 8,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
