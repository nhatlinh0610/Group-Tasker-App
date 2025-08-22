import '../../../../../../index.dart';

class DeleteTaskDialog {
  static void show(BuildContext context, Task task, GroupManager projectManager) {
    Navigator.pop(context);
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Xác nhận xóa'),
            content: Text('Bạn có chắc chắn muốn xóa công việc "${task.description}"?'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
              TextButton(
                onPressed: () => _confirmDeleteTask(context, task, projectManager),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('Xóa'),
              ),
            ],
          ),
    );
  }

  static void _confirmDeleteTask(BuildContext context, Task task, GroupManager projectManager) {
    Navigator.pop(context);

    final newTaskList = projectManager.taskList.where((t) => t.id != task.id).toList();
    final newAssignments = projectManager.assignmentList.where((a) => a.taskId != task.id).toList();

    context.read<GroupManagerCubit>().updateProjectManager(
      projectManager.copyWith(taskList: newTaskList, assignmentList: newAssignments),
    );
  }
}
