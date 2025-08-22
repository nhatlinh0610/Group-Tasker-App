import '../../../../index.dart';

class TaskDetailBody extends StatefulWidget {
  final String phaseId;
  final List<Task> tasks;
  final List<Members> staff;
  final List<Assignment> assignments;
  final GroupManager? groupManager;
  final bool isDarkMode;
  final TaskDetailViewModel viewModel;
  final Function(Task, List<Members>, List<Assignment>) onStaffSelection;

  const TaskDetailBody({
    super.key,
    required this.tasks,
    required this.staff,
    required this.assignments,
    required this.groupManager,
    required this.isDarkMode,
    required this.viewModel,
    required this.onStaffSelection,
    required this.phaseId,
  });

  @override
  State<TaskDetailBody> createState() => _TaskDetailBodyState();
}

class _TaskDetailBodyState extends State<TaskDetailBody> with TickerProviderStateMixin {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child:
          widget.tasks.isEmpty
              ? BuildEmptyState(icon: Icons.assignment_outlined, title: 'công việc')
              : Column(
                children: [
                  TaskDetailHeaderOfBody(
                    taskCount: widget.tasks.length,
                    isDarkMode: widget.isDarkMode,
                    icon: Icons.assignment,
                    title: 'Công việc hiện có',
                    onSubmissionStatusPressed:
                        () => widget.viewModel.showSubmissionStatus(
                          context,
                          widget.assignments,
                          widget.staff,
                          widget.tasks,
                          widget.phaseId.isNotEmpty ? widget.phaseId : '',
                        ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: widget.tasks.length,
                      itemBuilder: (context, index) => _buildTaskItem(index),
                    ),
                  ),
                ],
              ),
    );
  }

  Widget _buildTaskItem(int index) {
    final task = widget.tasks[index];
    final assignmentsForTask = widget.assignments.where((a) => a.taskId == task.id).toList();
    final staffList = widget.staff.where((s) => assignmentsForTask.any((a) => a.memberId == s.id)).toList();
    final daysLeft = TaskDetailHelpers.calculateDaysLeft(task.deadline);
    final isExpanded = widget.viewModel.isTaskExpanded(task.id);
    final assignment = widget.assignments.firstWhere((a) => a.taskId == task.id, orElse: () => Assignment.empty());
    final currentUser = context.read<GroupManagerCubit>().currentUser;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        gradient: widget.isDarkMode ? AppGradients.cardItemLightMode : AppGradients.cardItemDarkMode,
        borderRadius: borderRadiusGeometry16,
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(20), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () {
              setState(() {
                widget.viewModel.toggleTaskExpansion(task.id);
              });
            },
            onLongPress:
                () => widget.viewModel.showTaskOptionsMenu(context, task, widget.groupManager!, widget.isDarkMode),
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          task.description,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ),
                      Icon(isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.calendar_today_outlined, size: 16),
                          const SizedBox(width: 6),
                          Text(
                            'Hạn: ${TaskDetailHelpers.formatDate(task.deadline)}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: TaskDetailHelpers.getDeadlineColor(daysLeft).withAlpha(50),
                          borderRadius: borderRadiusGeometry16,
                        ),
                        child: Text(
                          TaskDetailHelpers.getDeadlineText(daysLeft),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: TaskDetailHelpers.getDeadlineColor(daysLeft),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOut,
            child:
                isExpanded
                    ? Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: _buildExpandedContent(task, staffList, assignment, currentUser),
                    )
                    : const SizedBox.shrink(),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildExpandedContent(Task task, List<Members> membersList, Assignment assignment, User currentUser) {
    final manageRole = context.read<GroupManagerCubit>().manageRole;
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Container(
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        decoration: BoxDecoration(
          color: widget.isDarkMode ? Colors.white.withAlpha(12) : Colors.black.withAlpha(8),
          borderRadius: borderRadiusGeometry16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.people_outline, size: 18),
                const SizedBox(width: 8),
                Text(
                  'Người phụ trách (${membersList.length})',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                manageRole
                    ? TextButton.icon(
                      onPressed: () => widget.onStaffSelection(task, widget.staff, widget.assignments),
                      icon: const Icon(Icons.add, size: 12),
                      style: TextButton.styleFrom(
                        backgroundColor: widget.isDarkMode ? Colors.blueGrey.withAlpha(30) : Colors.blue.withAlpha(30),
                        shape: RoundedRectangleBorder(borderRadius: borderRadiusGeometry16),
                      ),
                      label: const Text('Cập nhật'),
                    )
                    : const SizedBox.shrink(),
              ],
            ),
            const SizedBox(height: 12),
            membersList.isEmpty
                ? const Text('Chưa có người phụ trách', style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic))
                : Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: membersList.map((s) => StaffCardLite(members: s)).toList(),
                ),
            if (assignment.publicId != '' &&
                assignment.documentUrls != '' &&
                assignment.memberId == currentUser.uid) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed:
                        () => widget.viewModel.showSubmitDocumentDialog(
                          context,
                          widget.assignments.firstWhere((a) => a.taskId == task.id),
                        ),
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.grey.withAlpha(30),
                      shape: RoundedRectangleBorder(borderRadius: borderRadiusGeometry16),
                    ),
                    child: Text('Hủy', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            ],
            if (assignment.publicId == '' &&
                assignment.documentUrls == '' &&
                assignment.memberId == currentUser.uid) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed:
                        () => widget.viewModel.showSubmitDocumentDialog(
                          context,
                          widget.assignments.firstWhere((a) => a.taskId == task.id),
                        ),
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.grey.withAlpha(30),
                      shape: RoundedRectangleBorder(borderRadius: borderRadiusGeometry16),
                    ),
                    child: Text('Nộp tài liệu', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
