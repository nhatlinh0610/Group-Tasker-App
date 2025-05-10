import '/index.dart';

class ProjectManagerDetail extends StatefulWidget {
  final String groupId;
  const ProjectManagerDetail({super.key, required this.groupId});

  @override
  State<ProjectManagerDetail> createState() => _ProjectManagerDetailState();
}

class _ProjectManagerDetailState extends State<ProjectManagerDetail>
    with TickerProviderStateMixin {
  late TabController _tabController;
  bool _isDialogShowing = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });

    // Gọi API để lấy dữ liệu chi tiết dự án
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProjectManagerCubit>().readProjectManagerDetail(
        widget.groupId,
      );
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProjectManagerCubit, ProjectManagerState>(
      listenWhen: (previous, current) {
        // Chỉ gọi listener khi state thực sự thay đổi loại
        if (previous is ProjectManagerLoading &&
            current is ProjectManagerLoading) {
          return false; // Không gọi listener nếu cả hai đều là loading
        }
        return true;
      },
      listener: (context, state) {
        _handleStateChanges(context, state);
      },
      builder: (context, state) {
        if (state is ProjectManagerDetailLoaded &&
            state.projectManager.id == widget.groupId) {
          final group = state.projectManager;
          return _buildLoadedScaffold(context, group);
        }

        // Trạng thái loading ban đầu
        return Scaffold(
          appBar: AppBar(title: const Text('Chi tiết nhóm')),
          body: const Center(
            child: LoadingState(message: 'Đang tải dữ liệu...', size: 50),
          ),
        );
      },
    );
  }

  void _handleStateChanges(BuildContext context, ProjectManagerState state) {
    // Xử lý trạng thái loading
    if (state is ProjectManagerLoading) {
      if (!_isDialogShowing) {
        _isDialogShowing = true;
        LoadingDialog.show(
          context,
          message: state.message,
          indicatorType: LoadingIndicatorType.dots,
          animationType: LoadingAnimationType.pulse,
          color: Colors.purple,
        );
      }
    } else {
      if (_isDialogShowing) {
        LoadingDialog.hide(context);
        _isDialogShowing = false;
      }
    }

    // Xử lý trạng thái lỗi
    if (state is ProjectManagerError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.message), backgroundColor: Colors.red),
      );
    }
    // Xử lý khi dự án bị xóa
    else if (state is ProjectManagerDeleted) {
      if (state.projectManagerId == widget.groupId) {
        // Hiển thị thông báo thành công
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nhóm đã được xóa thành công')),
        );

        // Quay lại màn hình danh sách nhóm
        Navigator.of(context).pop(
          true,
        ); // Trả về true để thông báo cho màn hình trước đó rằng đã xóa thành công
      }
    }
  }

  Widget _buildLoadedScaffold(BuildContext context, dynamic group) {
    return Scaffold(
      appBar: ProjectManagerAppBar(group: group, tabController: _tabController),
      body: TabBarView(
        controller: _tabController,
        children: [
          PhasesList(projectManager: group),
          EmployeeList(projectManager: group),
          ChatScreen(staff: group.staffList),
        ],
      ),
      floatingActionButton:
          _tabController.index == 0
              ? FloatingActionButton(
                onPressed: () => _showAddPhaseDialog(context, group),
                child: const Icon(Icons.add),
              )
              : null,
    );
  }

  void _showAddPhaseDialog(BuildContext context, dynamic currentGroup) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AddPhaseDialog(
          onPhaseAdded: (phase) {
            final updatedPhaseList = List<Phase>.from(
              currentGroup.phaseList ?? [],
            )..add(phase);

            final updatedGroup = currentGroup.copyWith(
              phaseList: updatedPhaseList,
            );

            context.read<ProjectManagerCubit>().updateProjectManager(
              updatedGroup,
            );
          },
          nextOrderIndex: (currentGroup.phaseList?.length ?? 0),
        );
      },
    );
  }
}
