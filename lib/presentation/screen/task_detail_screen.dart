import '../../../../index.dart';

class TaskDetailScreen extends StatefulWidget {
  final Phase phase;
  final Function(String) onAddTask;
  final Function(List<Members>, String) updateStaffList;

  const TaskDetailScreen({super.key, required this.phase, required this.onAddTask, required this.updateStaffList});

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  late TaskDetailViewModel _viewModel;
  bool get isDarkMode => ThemeHelper.isDarkMode(context);

  @override
  void initState() {
    super.initState();
    _viewModel = TaskDetailViewModel();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GroupManagerCubit, GroupManagerState>(
      listener: (context, state) {
        if (state is GroupManagerError) {
          showErrorDialog(context, state.message);
        }
      },
      builder: (context, state) => _buildScaffold(state),
    );
  }

  Widget _buildScaffold(GroupManagerState state) {
    if (state is GroupManagerLoading) {
      return Scaffold(
        body: Column(
          children: [
            TaskDetailHeader(phase: widget.phase, currentTasks: [], isDarkMode: isDarkMode),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  gradient: isDarkMode ? AppGradients.backGroundDarkMode : AppGradients.backGroundLightMode,
                ),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
          ],
        ),
      );
    }

    final (currentTasks, currentStaff, currentAssignments, groupManager) = _extractStateData(state);

    return Scaffold(
      body: Column(
        children: [
          TaskDetailHeader(phase: widget.phase, currentTasks: currentTasks, isDarkMode: isDarkMode),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                gradient: isDarkMode ? AppGradients.backGroundDarkMode : AppGradients.backGroundLightMode,
              ),
              child: TaskDetailBody(
                tasks: currentTasks,
                staff: currentStaff,
                assignments: currentAssignments,
                groupManager: groupManager,
                isDarkMode: isDarkMode,
                viewModel: _viewModel,
                onStaffSelection:
                    (task, staff, assignments) =>
                        _viewModel.handleStaffSelection(context, task, staff, assignments, widget.updateStaffList),
                phaseId: widget.phase.id,
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: TaskDetailWidgets.buildFAB(() {
        widget.onAddTask(widget.phase.id);
      }),
    );
  }

  (List<Task>, List<Members>, List<Assignment>, GroupManager?) _extractStateData(GroupManagerState state) {
    if (state is GroupManagerDetailLoaded) {
      return (
        state.groupManager.taskList.where((task) => task.phaseId == widget.phase.id).toList(),
        state.groupManager.memberList,
        state.groupManager.assignmentList,
        state.groupManager,
      );
    }

    return (<Task>[], <Members>[], <Assignment>[], null);
  }
}
