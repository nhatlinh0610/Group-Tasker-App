import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo/bloc/group/project_cubit.dart';
import 'package:todo/data/models/remote/staff.dart';
import 'package:todo/presentation/group_deital/phase/phase_card.dart';

import '../../../core/utils/add_task_dialog.dart';
import '../../../data/models/remote/assignment.dart';
import '../../../data/models/remote/project_manager.dart';
import '../../../data/models/remote/task.dart';
import 'tab/employee_tab.dart';
import 'tab/info_tab.dart';
import 'tab/summary_tab.dart';

class PhasesList extends StatefulWidget {
  final ProjectManager projectManager;

  const PhasesList({Key? key, required this.projectManager}) : super(key: key);

  @override
  State<PhasesList> createState() => _PhasesListState();
}

class _PhasesListState extends State<PhasesList> {
  // Track which phase is expanded
  int? _expandedIndex;
  List<Staff> addStaffList = [];
  final TextEditingController nameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  // Animation duration
  final Duration _animationDuration = const Duration(milliseconds: 250);
  TaskStatus _currentStatus = TaskStatus.notStarted;
  DateTime deadline = DateTime.now().add(const Duration(days: 30));
  // Đặt dòng này ở trên cùng của class State chứa đoạn code tạo ReusableDialog
  final GlobalKey<ReusableDialogState> _dialogKey =
      GlobalKey<ReusableDialogState>();
  @override
  void initState() {
    super.initState();
  }

  void onSelectDate(DateTime currentDeadline) async {
    // Bước 1: Chọn ngày
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: currentDeadline,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      helpText: 'CHỌN NGÀY DEADLINE',
      cancelText: 'HỦY',
      confirmText: 'CHỌN',
    );

    if (pickedDate != null) {
      // Bước 2: Chọn giờ nếu ngày được chọn
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(currentDeadline),
        helpText: 'CHỌN GIỜ DEADLINE',
        cancelText: 'HỦY',
        confirmText: 'CHỌN',
      );

      if (pickedTime != null) {
        // Kết hợp ngày và giờ
        final DateTime updatedDeadline = DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          pickedTime.hour,
          pickedTime.minute,
        );
        setState(() {
          deadline = updatedDeadline;
        });
      }
    }
  }

  void onStatusChanged(TaskStatus? newStatus) {
    if (newStatus != null) {
      setState(() {
        _currentStatus = newStatus;
        print(_currentStatus);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final projectManager = widget.projectManager;
    return widget.projectManager.phaseList.isEmpty
        ? _buildEmptyState()
        : ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          itemCount: projectManager.phaseList.length,
          itemBuilder: (context, index) {
            final phase = projectManager.phaseList[index];
            final isExpanded = _expandedIndex == index;
            final taskList =
                projectManager.taskList
                    .where((task) => task.phaseId == phase.id)
                    .toList();

            return PhaseCard(
              index: index,
              phase: phase,
              taskList: taskList,
              isExpanded: isExpanded,
              animationDuration: _animationDuration,
              onToggleExpansion: _toggleExpansion,
              onAddTask: _handleAddTask,
            );
          },
        );
  }

  void _handleAddTask(String phaseId) async {
    final result = await showDialog(
      context: context,
      builder:
          (context) => ReusableDialog(
            titleOfDialog: "Thêm công việc mới",
            iconOfDialog: Icons.task_alt,
            tabTitles: ["Thông tin", "Thành viên", "Trạng thái"],
            tabContents: [
              InfoTab(
                nameController: nameController,
                descriptionController: descriptionController,
                deadline: deadline,
                status: _currentStatus,
                onDeadlineChanged: (selected) => onSelectDate(selected),
                onStatusChanged: onStatusChanged,
              ),
              EmployeeTab(
                staffList: widget.projectManager.staffList,
                formData: {},
                addStaffList: addStaffList,
              ),
              SummaryTab(
                nameController: nameController,
                descriptionController: descriptionController,
                deadline: deadline,
                status: _currentStatus,
                staffList: addStaffList,
                onTabChange: (index) {
                  final dialog =
                      context.findAncestorWidgetOfExactType<ReusableDialog>();
                  if (dialog != null) {
                    dialog.onTabChange!(index, context);
                  }
                },
              ),
            ],
            submitButtonText: "Lưu công việc",
            onSubmit: (_) => _createNewTask(phaseId),
          ),
    );

    if (result != null) {
      // Xử lý kết quả nếu cần
    }
  }

  void _createNewTask(String phaseId) {
    // Tạo ID công việc
    final taskId =
        '${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(9000) + 1000}';
    // Tạo task mới
    final newTask = Task(
      id: taskId,
      name: nameController.text,
      description: descriptionController.text,
      deadline: deadline,
      phaseId: phaseId,
      status: _currentStatus,
      progress: 0,
    );
    // Tạo assignments
    final newAssignments =
        addStaffList
            .where((staff) => staff.id != null)
            .map(
              (staff) => Assignment(
                taskId: newTask.id!,
                staffId: staff.id!,
                assignedDate: DateTime.now(),
                role: AssignmentRole.member,
              ),
            )
            .toList();
    // Cập nhật project
    final updatedProject = widget.projectManager.copyWith(
      taskList: [...widget.projectManager.taskList, newTask],
      assignmentList: [
        ...widget.projectManager.assignmentList,
        ...newAssignments,
      ],
    );
    // Cập nhật state
    context.read<ProjectManagerCubit>().updateProjectManager(updatedProject);
    // Reset form
    _resetForm();
  }

  void _resetForm() {
    nameController.clear();
    descriptionController.clear();
    addStaffList.clear();
    setState(() {
      _currentStatus = TaskStatus.notStarted;
      deadline = DateTime.now().add(const Duration(days: 30));
    });
  }

  Widget _buildEmptyState() {
    // Giữ nguyên hàm này
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.assignment_outlined,
            size: 64,
            color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Không có giai đoạn nào',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Giai đoạn sẽ hiển thị tại đây khi được tạo',
            textAlign: TextAlign.center, // Căn giữa nếu text dài
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
            ),
          ),
        ],
      ),
    );
  }

  void _toggleExpansion(int index) {
    setState(() {
      // Nếu đang mở phase khác thì đóng lại trước khi mở phase mới
      if (_expandedIndex != null && _expandedIndex != index) {
        _expandedIndex = index; // Mở cái mới ngay
      } else {
        _expandedIndex =
            _expandedIndex == index ? null : index; // Toggle cái hiện tại
      }
    });
  }
}
