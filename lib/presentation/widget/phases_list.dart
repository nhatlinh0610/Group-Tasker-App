import '../../index.dart';

class PhasesList extends StatefulWidget {
  final bool isEditMode;
  final GroupManager projectManager;
  final VoidCallback onCreatePressed;
  final Function(String) onEditPressed;

  final Function toggleEditMode;
  const PhasesList({
    super.key,
    required this.projectManager,
    required this.isEditMode,
    required this.onCreatePressed,
    required this.onEditPressed,
    required this.toggleEditMode,
  });

  @override
  State<PhasesList> createState() => _PhasesListState();
}

class _PhasesListState extends State<PhasesList> {
  int? _expandedIndex;
  final Set<String> _selectedPhaseIds = {};
  List<Members> addStaffList = [];
  final TextEditingController nameController = TextEditingController();
  DateTime _deadline = DateTime.now();
  final TextEditingController descriptionController = TextEditingController();
  int selectedStatus = 0;
  // Animation duration
  final Duration _animationDuration = const Duration(milliseconds: 250);
  final ValueNotifier<DateTime> deadlineNotifier = ValueNotifier(DateTime.now());
  @override
  void initState() {
    super.initState();
  }

  void onSelectDate(DateTime currentDeadline) async {
    setState(() {
      deadlineNotifier.value = currentDeadline;
      _deadline = currentDeadline;
    });
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  // Toggle chọn phase
  void _togglePhaseSelection(String phaseId) {
    setState(() {
      if (_selectedPhaseIds.contains(phaseId)) {
        _selectedPhaseIds.remove(phaseId);
      } else {
        _selectedPhaseIds.add(phaseId);
      }
    });
  }

  void updateStaffList(List<Members> newStaffList, String taskId) {
    final filteredAssignments =
        widget.projectManager.assignmentList.where((assignment) => assignment.taskId != taskId).toList();
    final newAssignments =
        newStaffList
            .map(
              (staff) => Assignment(
                taskId: taskId,
                memberId: staff.id,
                assignedDate: DateTime.now(),
                publicId: '',
                documentUrls: '',
              ),
            )
            .toList();
    final updatedProject = widget.projectManager.copyWith(assignmentList: [...filteredAssignments, ...newAssignments]);

    context.read<GroupManagerCubit>().updateProjectManager(updatedProject);
  }

  void removeSelectedPhases() {
    final updatedPhaseList =
        widget.projectManager.phaseList.where((phase) => !_selectedPhaseIds.contains(phase.id)).toList();

    final updatedTaskList =
        widget.projectManager.taskList.where((task) => !_selectedPhaseIds.contains(task.phaseId)).toList();

    final updatedProject = widget.projectManager.copyWith(phaseList: updatedPhaseList, taskList: updatedTaskList);

    context.read<GroupManagerCubit>().updateProjectManager(updatedProject);

    setState(() {
      _selectedPhaseIds.clear();
    });
    widget.toggleEditMode();
  }

  void _deleteSelectedPhases() async {
    if (_selectedPhaseIds.isEmpty) return;

    final confirmed = await DialogHelper.showDeleteConfirmation(
      context: context,
      itemDescription:
          '${_selectedPhaseIds.length} giai đoạn đã chọn? Tất cả công việc trong các giai đoạn này cũng sẽ bị xóa.',
    );

    if (confirmed) {
      removeSelectedPhases(); // Hàm đã tạo trước đó
    }
  }

  List<Phase> _getFilteredPhases() {
    final allPhases = widget.projectManager.phaseList;

    switch (selectedStatus) {
      case 0:
        return allPhases;
      case 1: // Đang làm
        return allPhases.where((phase) => _isPhaseInProgress(phase)).toList();
      case 2: // Đã hoàn thành
        return allPhases.where((phase) => _isPhaseCompleted(phase)).toList();
      default:
        return allPhases;
    }
  }

  // Kiểm tra phase có đang làm không
  bool _isPhaseInProgress(Phase phase) {
    final phaseTasks = widget.projectManager.taskList.where((task) => task.phaseId == phase.id).toList();

    if (phaseTasks.isEmpty) return true; // Phase không có task thì coi như đang làm

    // Nếu có ít nhất 1 task chưa hoàn thành thì phase đang làm
    return phaseTasks.any((task) => task.status != TaskStatus.completed);
  }

  // Kiểm tra phase có đã hoàn thành không
  bool _isPhaseCompleted(Phase phase) {
    final phaseTasks = widget.projectManager.taskList.where((task) => task.phaseId == phase.id).toList();

    if (phaseTasks.isEmpty) return false; // Phase không có task thì chưa hoàn thành

    // Tất cả task phải hoàn thành thì phase mới hoàn thành
    return phaseTasks.every((task) => task.status == TaskStatus.completed);
  }

  // Đếm số phase đã hoàn thành
  int _getCompletedCount() {
    return widget.projectManager.phaseList.where((phase) => _isPhaseCompleted(phase)).length;
  }

  // Đếm số phase đang làm
  int _getPendingCount() {
    return widget.projectManager.phaseList.where((phase) => _isPhaseInProgress(phase)).length;
  }

  @override
  Widget build(BuildContext context) {
    final projectManager = widget.projectManager;
    final filteredPhases = _getFilteredPhases(); // Lấy danh sách đã lọc
    return Scaffold(
      body: Column(
        children: [
          BuildStatusDropdown(
            statusList: ['Tất cả', 'Đang làm', 'Đã hoàn thành'],
            selectedIndex: selectedStatus,
            onChanged: (index) {
              setState(() {
                selectedStatus = index;
              });
            },
            completedCount: _getCompletedCount(),
            pendingCount: _getPendingCount(),
          ),
          Expanded(
            child:
                filteredPhases.isEmpty
                    ? BuildEmptyState(
                      icon: Icons.assignment_outlined,
                      title: 'giai đoạn',
                      onCreatePressed: () => widget.onCreatePressed(),
                    )
                    : Stack(
                      children: [
                        ReorderableListView.builder(
                          proxyDecorator: (Widget child, int index, Animation<double> animation) {
                            return Material(
                              color: Colors.transparent, // Hoàn toàn trong suốt
                              elevation: 0, // Không có đổ bóng
                              child: child,
                            );
                          },
                          padding:
                              widget.isEditMode
                                  ? EdgeInsets.only(
                                    top: 72, // Thêm padding cho button xóa ở trên
                                    left: 12,
                                    right: 12,
                                    bottom: 16,
                                  )
                                  : null,
                          // Thêm thuộc tính này để hỗ trợ kéo thả
                          onReorder: (oldIndex, newIndex) {
                            setState(() {
                              if (oldIndex < newIndex) {
                                newIndex -= 1;
                              }
                              final item = filteredPhases.removeAt(oldIndex);
                              filteredPhases.insert(newIndex, item);
                              _savePhaseOrder();
                            });
                          },
                          itemCount: filteredPhases.length,
                          itemBuilder: (context, index) {
                            final phase = filteredPhases[index];
                            final isExpanded = _expandedIndex == index;
                            final taskList = projectManager.taskList.where((task) => task.phaseId == phase.id).toList();
                            final isSelected = _selectedPhaseIds.contains(phase.id);
                            return widget.isEditMode
                                ? EditablePhaseCard(
                                  phase: phase,
                                  key: ValueKey(phase.id), // Thêm key ở đây
                                  isSelected: isSelected,
                                  taskList: taskList,
                                  togglePhaseSelection: _togglePhaseSelection,
                                )
                                : PhaseCard(
                                  key: ValueKey(phase.id),
                                  // Bắt buộc phải có key cho ReorderableListView
                                  index: index,
                                  phase: phase,
                                  taskList: taskList,
                                  isExpanded: isExpanded,
                                  animationDuration: _animationDuration,
                                  onToggleExpansion: _toggleExpansion,
                                  onAddTask: _handleAddTask,
                                  assignmentList: projectManager.assignmentList,
                                  staff: [],
                                  updateStaffList: updateStaffList,
                                  onEditPhase: () => widget.onEditPressed(phase.id),
                                );
                          },
                        ),
                        // nút xóa ở trên cùng
                        if (widget.isEditMode)
                          BuildDeleteButtonWidget(
                            isEditMode: widget.isEditMode,
                            selectedPhaseIds: _selectedPhaseIds,
                            deleteSelectedPhases: _deleteSelectedPhases,
                          ),
                      ],
                    ),
          ),
        ],
      ),
    );
  }

  void _savePhaseOrder() {
    // Thực hiện lưu trữ thứ tự mới của các phase
    final updatedProject = widget.projectManager;
    context.read<GroupManagerCubit>().updateProjectManager(updatedProject);
  }

  void _handleAddTask(String phaseId) async {
    final result = await showDialog(
      context: context,
      builder:
          (context) => ReusableDialog(
            titleOfDialog: "Thêm công việc mới",
            iconOfDialog: Icons.task_alt,
            tabTitles: ["Thông tin", "Thành viên", "Trạng thái"],
            tabContents: [
              InfoTab(
                descriptionController: descriptionController,
                onDeadlineChanged: (selected) => onSelectDate(selected),
                initDate: _deadline,
              ),
              MembersTab(
                memberList: widget.projectManager.memberList,
                addMemberList: addStaffList,
                groupOwnerId: widget.projectManager.groupOwnerId,
              ),
              SummaryTab(
                descriptionController: descriptionController,
                deadlineNotifier: deadlineNotifier,
                status: TaskStatus.inProgress,
                staffList: addStaffList,
                onTabChange: (index) {
                  final dialog = context.findAncestorWidgetOfExactType<ReusableDialog>();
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
    final taskId = '${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(9000) + 1000}';
    // Tạo task mới
    final newTask = Task(
      id: taskId,
      description: descriptionController.text,
      deadline: deadlineNotifier.value,
      phaseId: phaseId,
      status: TaskStatus.inProgress,
      progress: 0,
    );
    // Tạo assignments
    final newAssignments =
        addStaffList
            .where((staff) => staff.id != null)
            .map(
              (staff) => Assignment(
                taskId: newTask.id,
                memberId: staff.id,
                assignedDate: DateTime.now(),
                publicId: '',
                documentUrls: '',
              ),
            )
            .toList();
    // Cập nhật project
    final updatedProject = widget.projectManager.copyWith(
      taskList: [...widget.projectManager.taskList, newTask],
      assignmentList: [...widget.projectManager.assignmentList, ...newAssignments],
    );
    // Cập nhật state
    context.read<GroupManagerCubit>().updateProjectManager(updatedProject);
    // Reset form
    _resetForm();
  }

  void _resetForm() {
    nameController.clear();
    descriptionController.clear();
    addStaffList.clear();
    setState(() {
      deadlineNotifier.value = DateTime.now().add(const Duration(days: 30));
    });
  }

  void _toggleExpansion(int index) {
    setState(() {
      if (_expandedIndex != null && _expandedIndex != index) {
        _expandedIndex = index; // Mở cái mới ngay
      } else {
        _expandedIndex = _expandedIndex == index ? null : index; // Toggle cái hiện tại
      }
    });
  }
}
