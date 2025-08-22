import '../../index.dart';

class EditablePhaseCard extends StatelessWidget {
  final Phase phase;
  final bool isSelected;
  final List<Task> taskList;
  final Function(String) togglePhaseSelection;

  const EditablePhaseCard({
    super.key,
    required this.phase,
    required this.isSelected,
    required this.taskList,
    required this.togglePhaseSelection,
  });

  @override
  Widget build(BuildContext context) {
    final completedTasks = taskList.where((task) => task.status == TaskStatus.completed).length;
    final progress = taskList.isEmpty ? 0.0 : completedTasks / taskList.length;

    return GestureDetector(
      key: ValueKey(phase.id),
      onTap: () => togglePhaseSelection(phase.id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFFEEF1) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: isSelected ? basePink : Colors.grey.shade200, width: isSelected ? 2 : 1),
          boxShadow: [
            BoxShadow(color: isSelected ? fadedPink30 : fadedBlack4, blurRadius: 8, offset: const Offset(0, 3)),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Checkbox
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? basePink : Colors.transparent,
                  border: Border.all(color: isSelected ? basePink : Colors.grey.shade400, width: 2),
                ),
                child: isSelected ? const Center(child: Icon(Icons.check, size: 16, color: Colors.white)) : null,
              ),
              const SizedBox(width: 16),

              // Phase info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      phase.name,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                        color: isSelected ? basePink : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.task_alt_outlined, size: 14, color: isSelected ? fadedPink70 : Colors.grey.shade600),
                        const SizedBox(width: 6),
                        Text(
                          '${completedTasks}/${taskList.length} công việc hoàn thành',
                          style: TextStyle(color: isSelected ? fadedPink80 : Colors.grey.shade700, fontSize: 13),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Stack(
                      children: [
                        // Background progress bar
                        Container(
                          height: 8,
                          decoration: BoxDecoration(
                            color: isSelected ? fadedPink15 : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),

                        // Foreground progress bar
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          height: 8,
                          width: progress * MediaQuery.of(context).size.width * 0.66,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors:
                                  isSelected ? [basePink, darkerPink] : [Colors.blue.shade400, Colors.blue.shade600],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            borderRadius: BorderRadius.circular(4),
                            boxShadow: [
                              BoxShadow(
                                color: isSelected ? fadedPink30 : fadedBlue20,
                                blurRadius: 4,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
