import '../../../../index.dart';

class TaskDetailViewModel {
  Set<String> expandedTaskIds = <String>{};
  final cloudinary = CloudinaryService();

  bool isTaskExpanded(String taskId) => expandedTaskIds.contains(taskId);

  void toggleTaskExpansion(String taskId) {
    if (expandedTaskIds.contains(taskId)) {
      expandedTaskIds.remove(taskId);
    } else {
      expandedTaskIds.add(taskId);
    }
  }

  Future<void> handleStaffSelection(
    BuildContext context,
    Task task,
    List<Members> staff,
    List<Assignment> assignment,
    Function(List<Members>, String) updateStaffList,
  ) async {
    final assignmentsForTask = assignment.where((a) => a.taskId == task.id).toList();
    final currentStaffForTask = staff.where((staff) => assignmentsForTask.any((a) => a.memberId == staff.id)).toList();

    final selectedStaff = await StaffSelectionHelper.showStaffSelectionDialog(
      context: context,
      availableStaff: staff,
      selectedStaff: currentStaffForTask,
      multiSelect: true,
      title: 'Chọn thành viên',
    );

    if (selectedStaff != null) {
      updateStaffList(selectedStaff, task.id);
    }
  }

  void showTaskOptionsMenu(BuildContext context, Task task, GroupManager projectManager, bool isDarkMode) {
    showDialog(
      context: context,
      barrierColor: Colors.black26,
      builder:
          (context) => TaskDetailWidgets.buildOptionsDialog(
            context,
            task,
            projectManager,
            isDarkMode,
            (task, projectManager) => EditTaskDialog.show(context, task, projectManager),
            (task, projectManager) => DeleteTaskDialog.show(context, task, projectManager),
          ),
    );
  }

  void showSubmitDocumentDialog(BuildContext context, Assignment assignment) {
    SubmitDocumentDialog.show(context, assignment, cloudinary);
  }

  void showSubmissionStatus(
    BuildContext context,
    List<Assignment> assignment,
    List<Members> staff,
    List<Task> tasks,
    String phaseId,
  ) {
    final phaseTasks = tasks.where((task) => task.phaseId == phaseId).toList();
    final phaseAssignments = assignment.where((a) => phaseTasks.any((task) => task.id == a.taskId)).toList();
    final tasksWithAssignments = phaseTasks.where((task) => phaseAssignments.any((a) => a.taskId == task.id)).toList();
    ShowSubmissionStatus.show(
      context: context,
      assignments: assignment,
      staffList: staff,
      tasks: tasksWithAssignments,
      phaseId: phaseId,
    );
  }

  bool isImageFile(String url) {
    final imageExtensions = ['.jpg', '.jpeg', '.png', '.gif', '.bmp', '.webp'];
    return imageExtensions.any((ext) => url.toLowerCase().endsWith(ext));
  }

  IconData getFileIcon(String url) {
    final extension = url.split('.').last.toLowerCase();
    switch (extension) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'doc':
      case 'docx':
        return Icons.description;
      case 'xls':
      case 'xlsx':
        return Icons.table_chart;
      case 'ppt':
      case 'pptx':
        return Icons.slideshow;
      case 'zip':
      case 'rar':
        return Icons.archive;
      default:
        return Icons.insert_drive_file;
    }
  }

  String getFileName(String url) {
    return url.split('/').last.split('?').first;
  }

  void openDocument(String url, BuildContext context) async {
    final fileName = Uri.parse(url).pathSegments.last;
    final directory = Directory('/storage/emulated/0/Download');
    final file = File('${directory.path}/$fileName');

    if (await file.exists()) {
      final result = await OpenFilex.open(file.path);
      if (result.type == ResultType.noAppToOpen && context.mounted) {
        DialogSnackBarHelper.showError(context, 'Không có ứng dụng nào để mở tệp: $fileName');
      } else if (result.type == ResultType.error && context.mounted) {
        DialogSnackBarHelper.showError(context, 'Lỗi khi mở tệp: $fileName');
      }
    } else {
      if (context.mounted) {
        final downFilePath = await cloudinary.downloadFileToDownloads(url, context);
        if (downFilePath && context.mounted) {
          DialogSnackBarHelper.showSuccess(context, 'Đã tải xuống tệp: $fileName');
        } else if (context.mounted) {
          DialogSnackBarHelper.showError(context, 'Không thể tải xuống tệp: $fileName');
        }
      }
    }
  }
}
