import '../../../../../../index.dart';

class EditTaskDialog {
  static void show(BuildContext context, Task task, GroupManager projectManager) {
    Navigator.pop(context);
    final controller = TextEditingController(text: task.description);

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Sửa công việc'),
            content: TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: 'Mô tả công việc',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
              TextButton(
                onPressed: () => _saveEditedTask(context, task, controller.text, projectManager),
                child: const Text('Lưu'),
              ),
            ],
          ),
    );
  }

  static void _saveEditedTask(
    BuildContext context,
    Task task,
    String newDescription,
    GroupManager projectManager,
  ) {
    if (newDescription.trim().isEmpty) return;

    final updatedTask = task.copyWith(description: newDescription);
    final newTasksList =
        projectManager.taskList.map((t) => t.id == updatedTask.id ? updatedTask : t).toList();

    context.read<GroupManagerCubit>().updateProjectManager(
      projectManager.copyWith(taskList: newTasksList),
    );

    Navigator.pop(context);
  }
}
