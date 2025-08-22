import '../../../../../index.dart';

class TaskDetailWidgets {
  static Widget buildOptionsDialog(
    BuildContext context,
    Task task,
    GroupManager projectManager,
    bool isDarkMode,
    Function(Task, GroupManager) onEditTask,
    Function(Task, GroupManager) onDeleteTask,
  ) {
    return ReusableOptionsDialog(
      options: [
        OptionItem(
          icon: Icons.edit_rounded,
          title: 'Sửa công việc',
          color: const Color(0xFF4299E1),
          onTap: () => onEditTask(task, projectManager),
        ),
        OptionItem(
          icon: Icons.delete_rounded,
          title: 'Xóa công việc',
          color: const Color(0xFFE53E3E),
          onTap: () => onDeleteTask(task, projectManager),
        ),
      ],
      isDarkMode: isDarkMode,
    );
  }

  static Widget buildFAB(VoidCallback onPressed) => FloatingActionButton(
    onPressed: onPressed,
    backgroundColor: const Color(0xFF2E86DE),
    child: const Icon(Icons.add),
  );
}
