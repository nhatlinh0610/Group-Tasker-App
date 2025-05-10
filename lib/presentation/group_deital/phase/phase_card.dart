import 'package:flutter/material.dart';

import '../../../core/utils/timeline_widget_util.dart';
import '../../../data/models/remote/phase.dart';
import '../../../data/models/remote/task.dart';
import 'tab/widget/buildTaskItem.dart';

class PhaseCard extends StatelessWidget {
  final int index;
  final Phase phase;
  final List<Task> taskList;
  final bool isExpanded;
  final Duration animationDuration;
  final Function(int) onToggleExpansion;
  final Function(String) onAddTask;

  const PhaseCard({
    Key? key,
    required this.index,
    required this.phase,
    required this.taskList,
    required this.isExpanded,
    this.animationDuration = const Duration(milliseconds: 300),
    required this.onToggleExpansion,
    required this.onAddTask,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final phaseTitle = 'Giai Đoạn ${index + 1} - ${phase.name ?? ""}';
    final phaseDescription = phase.description ?? 'Chưa có mô tả';

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Phase header with gradient background
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  theme.colorScheme.primaryContainer,
                  theme.colorScheme.primary.withOpacity(0.7),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              leading: CircleAvatar(
                backgroundColor: theme.colorScheme.background,
                foregroundColor: theme.colorScheme.primary,
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              title: Text(
                phaseTitle,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onPrimary,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  phaseDescription,
                  style: TextStyle(
                    color: theme.colorScheme.onPrimary.withOpacity(0.9),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              trailing: IconButton(
                icon: AnimatedRotation(
                  turns: isExpanded ? 0.5 : 0.0,
                  duration: animationDuration,
                  child: const Icon(Icons.keyboard_arrow_down),
                ),
                onPressed: () => onToggleExpansion(index),
                color: theme.colorScheme.onPrimary,
              ),
              onTap: () => onToggleExpansion(index),
            ),
          ),
          // Expandable content
          AnimatedContainer(
            duration: animationDuration,
            curve: Curves.easeInOut,
            height:
                isExpanded
                    ? (taskList.isEmpty
                            ? 0
                            : (120 * taskList.length).toDouble()) +
                        120
                    : 0,
            color: theme.colorScheme.surface,
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.list_alt,
                          size: 18,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Công việc hiện có: ${taskList.length}',
                            style: TextStyle(
                              fontSize: 15,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Phase progress indicator
                    LinearProgressIndicator(
                      value: _calculateProgress(),
                      backgroundColor: theme.colorScheme.primaryContainer,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        theme.colorScheme.primary,
                      ),
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(3),
                    ),
                    Container(
                      height: (120 * taskList.length).toDouble(),
                      child:
                          taskList.isEmpty
                              ? Center(child: Text('Không có công việc nào'))
                              : SingleChildScrollView(
                                physics: const NeverScrollableScrollPhysics(),
                                child: Column(
                                  children: List.generate(taskList.length, (
                                    taskIndex,
                                  ) {
                                    final task = taskList[taskIndex];
                                    final isLastItem =
                                        taskIndex == taskList.length - 1;

                                    return Padding(
                                      padding: const EdgeInsets.only(left: 10),
                                      child: SizedBox(
                                        height: 120,
                                        child: TimelineWidget(
                                          isLast: isLastItem,
                                          customWidget: buildTaskItem(
                                            task,
                                            context,
                                          ),
                                          customWidgetHeight: 100,
                                          lineWidth: 3,
                                          lineColor:
                                              theme
                                                  .colorScheme
                                                  .primaryContainer,
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                              ),
                    ),
                    taskList.isEmpty ? SizedBox(height: 10) : SizedBox(),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () => onAddTask(phase.id),
                            icon: const Icon(Icons.add_task),
                            label: const Text('Thêm task'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: theme.colorScheme.primary,
                              side: BorderSide(
                                color: theme.colorScheme.primary,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                            onPressed: () => _viewPhaseDetails(context),
                            icon: const Icon(Icons.visibility),
                            label: const Text('Xem chi tiết'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: theme.colorScheme.primary,
                              foregroundColor: theme.colorScheme.onPrimary,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Tính toán tiến độ của giai đoạn dựa trên số lượng task đã hoàn thành
  double _calculateProgress() {
    if (taskList.isEmpty) return 0.0;
    int completedTasks =
        taskList.where((task) => task.status.name == 'completed').length;
    return completedTasks / taskList.length;
  }

  // Phương thức xem chi tiết giai đoạn
  void _viewPhaseDetails(BuildContext context) {
    // Navigate to phase details screen
    // Navigator.of(context).push(
    //   MaterialPageRoute(
    //     builder: (context) => PhaseDetailsScreen(phase: phase, taskList: taskList),
    //   ),
    // );
  }
}
