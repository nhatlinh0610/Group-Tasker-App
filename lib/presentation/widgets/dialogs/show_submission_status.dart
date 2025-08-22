import '../../../../index.dart';

class ShowSubmissionStatus {
  static final viewModel = TaskDetailViewModel();
  static void show({
    required BuildContext context,
    required List<Task> tasks,
    required List<Assignment> assignments,
    required List<Members> staffList,
    required String phaseId,
  }) {
    final phaseTasks = tasks.where((task) => task.phaseId == phaseId).toList();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return DefaultTabController(
          length: 2,
          child: AlertDialog(
            title: const Text('Trạng thái hoàn thành'),
            content: SizedBox(
              width: double.maxFinite,
              height: 600,
              child: Column(
                children: [
                  const TabBar(
                    tabs: [
                      Tab(icon: Icon(Icons.check_circle), text: 'Đã nộp'),
                      Tab(icon: Icon(Icons.pending), text: 'Chưa nộp'),
                    ],
                  ),
                  Expanded(
                    child:
                        phaseTasks.isEmpty
                            ? const Center(child: Text('Chưa có task nào trong phase này'))
                            : TabBarView(
                              children: [
                                _buildSubmittedTab(
                                  phaseTasks,
                                  assignments,
                                  staffList,
                                  dialogContext, // Sử dụng dialogContext
                                ),
                                _buildNotSubmittedTab(
                                  phaseTasks,
                                  assignments,
                                  staffList,
                                  dialogContext, // Sử dụng dialogContext
                                ),
                              ],
                            ),
                  ),
                ],
              ),
            ),
            actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Đóng'))],
          ),
        );
      },
    );
  }

  static Widget _buildSubmittedTab(
    List<Task> tasks,
    List<Assignment> assignments,
    List<Members> staffList,
    BuildContext dialogContext, // Đổi tên tham số cho rõ ràng
  ) {
    return ListView.builder(
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        final taskAssignments = assignments.where((a) => a.taskId == task.id).toList();
        final submittedAssignments = taskAssignments.where((a) => a.documentUrls.isNotEmpty).toList();

        if (submittedAssignments.isEmpty) return const SizedBox.shrink();

        return _buildTaskSubmissionCard(
          task,
          submittedAssignments,
          staffList,
          true,
          dialogContext, // Truyền dialogContext
        );
      },
    );
  }

  static Widget _buildNotSubmittedTab(
    List<Task> tasks,
    List<Assignment> assignments,
    List<Members> staffList,
    BuildContext dialogContext, // Đổi tên tham số cho rõ ràng
  ) {
    return ListView.builder(
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        final taskAssignments = assignments.where((a) => a.taskId == task.id).toList();
        final notSubmittedAssignments = taskAssignments.where((a) => a.documentUrls.isEmpty).toList();

        if (notSubmittedAssignments.isEmpty) return const SizedBox.shrink();

        return _buildTaskSubmissionCard(
          task,
          notSubmittedAssignments,
          staffList,
          false,
          dialogContext, // Truyền dialogContext
        );
      },
    );
  }

  static Widget _buildTaskSubmissionCard(
    Task task,
    List<Assignment> assignments,
    List<Members> staffList,
    bool isSubmitted,
    BuildContext dialogContext, // Đổi tên tham số cho rõ ràng
  ) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: isSubmitted ? Colors.green : Colors.orange,
          child: Icon(isSubmitted ? Icons.check : Icons.pending, size: 20),
        ),
        title: Text(task.description, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
          '${assignments.length} ${isSubmitted ? 'đã nộp' : 'chưa nộp'}',
          style: TextStyle(color: isSubmitted ? Colors.green : Colors.orange, fontWeight: FontWeight.w500),
        ),
        children:
            assignments.map((assignment) {
              final staff = staffList.firstWhere((s) => s.id == assignment.memberId);
              return _buildStaffSubmissionTile(
                staff,
                assignment,
                isSubmitted,
                dialogContext, // Truyền dialogContext
              );
            }).toList(),
      ),
    );
  }

  static Widget _buildStaffSubmissionTile(
    Members staff,
    Assignment assignment,
    bool isSubmitted,
    BuildContext dialogContext, // Đổi tên tham số cho rõ ràng
  ) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: Colors.blue.withAlpha((0.1 * 255).round()),
                child: const Icon(Icons.person, size: 18, color: Colors.blue),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(staff.id, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    Text(staff.id, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ),
              if (isSubmitted && assignment.documentUrls.isNotEmpty)
                // Hiển thị file/ảnh nhỏ
                GestureDetector(
                  onTap:
                      () => viewModel.openDocument(
                        assignment.documentUrls,
                        dialogContext, // Sử dụng dialogContext
                      ),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      borderRadius: borderRadiusGeometry8,
                      border: Border.all(color: Colors.grey.withAlpha((0.3 * 255).round())),
                    ),
                    child: ClipRRect(
                      borderRadius: borderRadiusGeometry8,
                      child:
                          viewModel.isImageFile(assignment.documentUrls)
                              ? Image.network(
                                assignment.documentUrls,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: double.infinity,
                              )
                              : Container(
                                color: Colors.grey.withAlpha((0.1 * 255).round()),
                                child: Icon(
                                  viewModel.getFileIcon(assignment.documentUrls),
                                  size: 20,
                                  color: Colors.grey[600],
                                ),
                              ),
                    ),
                  ),
                )
              else
                // Hiển thị trạng thái chưa nộp
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.orange.withAlpha((0.1 * 255).round()),
                    borderRadius: borderRadiusGeometry8,
                    border: Border.all(color: Colors.orange.withAlpha((0.3 * 255).round())),
                  ),
                  child: const Text(
                    'Chưa nộp',
                    style: TextStyle(color: Colors.orange, fontSize: 10, fontWeight: FontWeight.w600),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
