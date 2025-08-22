import '../../index.dart';

class PhaseCard extends StatelessWidget {
  final List<Members> staff;
  final int index;
  final Phase phase;
  final List<Task> taskList;
  final bool isExpanded;
  final Duration animationDuration;
  final Function(int) onToggleExpansion;
  final Function onAddTask;
  final VoidCallback onEditPhase;
  final Function(List<Members>, String) updateStaffList;

  final List<Assignment> assignmentList;
  const PhaseCard({
    super.key,
    required this.index,
    required this.phase,
    required this.taskList,
    required this.isExpanded,
    this.animationDuration = const Duration(milliseconds: 300),
    required this.onToggleExpansion,
    required this.onAddTask,
    required this.onEditPhase,
    required this.assignmentList,
    required this.staff,
    required this.updateStaffList,
  });

  @override
  Widget build(BuildContext context) {
    final phaseTitle = 'Giai Đoạn ${index + 1} - ${phase.name}';
    bool isDarkMode = context.read<ThemeCubit>().state.isDarkMode;
    return Card(
      margin: const EdgeInsets.only(left: 8, right: 8, top: 8),
      elevation: 2,
      color: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          BuildItemList(
            showStatus: true,
            animation: true,
            title: phaseTitle,
            index: index,
            isExpanded: isExpanded,
            dateTime: phase.startDate,
            endDate: phase.endDate,
            onToggle: () {
              onToggleExpansion(index);
            },
            borderRadius: BorderRadius.only(topRight: Radius.circular(16), topLeft: Radius.circular(16)),
          ),
          AnimatedContainer(
            duration: animationDuration,
            curve: Curves.easeInOut,
            decoration: BoxDecoration(
              gradient: isDarkMode ? AppGradients.backGroundDarkMode : AppGradients.backGroundLightMode,
            ),
            height: isExpanded ? 130 : 0,
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: Padding(
                padding: kPaddingAll16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.list_alt, size: 18),
                        const SizedBox(width: 8),
                        Expanded(child: Text('Nhiệm vụ hiện có: ${taskList.length}', style: TextStyle(fontSize: 12))),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Phase progress indicator
                    LinearProgressIndicator(
                      value: _calculateProgress(),
                      backgroundColor: isDarkMode ? primaryPurple.withAlpha(30) : accentColor.withAlpha(30),
                      valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(3),
                    ),

                    SizedBox(height: 20),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () {
                              onEditPhase();
                            },
                            icon: const Icon(Icons.add_task),
                            label: const Text('Sửa giai đoạn'),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                            onPressed: () => _viewPhaseDetails(context),
                            icon: const Icon(Icons.visibility),
                            label: const Text('Xem chi tiết'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  taskList.isEmpty ? Colors.grey.withAlpha(50) : null, // Mờ nút khi không có task
                              foregroundColor: taskList.isEmpty ? Colors.grey : null, // Màu chữ/icon khi disabled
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
    int completedTasks = taskList.where((task) => task.status.name == 'completed').length;
    return completedTasks / taskList.length;
  }

  void _viewPhaseDetails(BuildContext context) {
    navigateTo(
      context,
      TaskDetailScreen(phase: phase, onAddTask: (_) => onAddTask(phase.id), updateStaffList: updateStaffList),
    );
  }
}
