import '../../index.dart';

class GroupManagerDetail extends StatefulWidget {
  final String groupId;

  const GroupManagerDetail({super.key, required this.groupId});

  @override
  State<GroupManagerDetail> createState() => _GroupManagerDetailState();
}

class _GroupManagerDetailState extends State<GroupManagerDetail> with TickerProviderStateMixin {
  late TabController _tabController;
  late GroupManagerDetailViewModel _viewModel;

  bool get isDarkMode => context.read<ThemeCubit>().state.isDarkMode;

  @override
  void initState() {
    super.initState();
    _setupTabController();
    _setupViewModel();
  }

  void _setupTabController() {
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (mounted) {
        setState(() {
          _viewModel.setCurrentTabIndex(_tabController.index);
        });
      }
    });
  }

  void _setupViewModel() {
    _viewModel = GroupManagerDetailViewModel(
      groupManagerCubit: context.read<GroupManagerCubit>(),
      groupId: widget.groupId,
    );
    _viewModel.initialize();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GroupManagerCubit, GroupManagerState>(
      listenWhen: _viewModel.shouldListen,
      buildWhen: _viewModel.shouldRebuild,
      listener: (context, state) => _handleStateChanges(context, state),
      builder: (context, state) => _buildContent(context, state),
    );
  }

  Widget _buildContent(BuildContext context, GroupManagerState state) {
    if (state is GroupManagerDetailLoaded && state.groupManager.id == widget.groupId) {
      final group = state.groupManager;
      return _buildLoadedScaffold(context, group);
    }

    return const Scaffold(body: Center(child: LoadingState(message: 'Đang tải dữ liệu...', size: 50)));
  }

  void _handleStateChanges(BuildContext context, GroupManagerState state) {
    _viewModel.handleLoadingState(context, state);
    _handleErrorState(context, state);
    _handleDeletedState(context, state);
  }

  void _handleErrorState(BuildContext context, GroupManagerState state) {
    if (state is GroupManagerError) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message), backgroundColor: Colors.red));
    }
  }

  void _handleDeletedState(BuildContext context, GroupManagerState state) {
    if (state is GroupManagerDeleted && state.projectManagerId == widget.groupId) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Nhóm đã được xóa thành công'), backgroundColor: accentColor));
      Navigator.of(context).pop(true);
    }
  }

  Widget _buildLoadedScaffold(BuildContext context, GroupManager group) {
    return Container(
      decoration: BoxDecoration(
        gradient: isDarkMode ? AppGradients.backGroundDarkMode : AppGradients.backGroundLightMode,
      ),
      child: Scaffold(
        appBar: ProjectManagerAppBar(
          group: group,
          tabController: _tabController,
          onEditPhase: () => setState(() => _viewModel.toggleEditMode()),
          isDarkTheme: isDarkMode,
          isEditMode: _viewModel.isEditMode,
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            PhasesList(
              projectManager: group,
              isEditMode: _viewModel.isEditMode,
              onCreatePressed: () => _viewModel.showAddPhaseDialog(context, group),
              toggleEditMode: () => setState(() => _viewModel.toggleEditMode()),
              onEditPressed: (String phaseId) => _viewModel.showEditPhaseDialog(context, group, phaseId),
            ),
            MembersList(projectManager: group),
            ChatScreen(members: group.memberList, projectId: widget.groupId),
          ],
        ),
        floatingActionButton:
            _viewModel.shouldShowFloatingActionButton(group)
                ? FloatingActionButton(
                  onPressed: () => _viewModel.showAddPhaseDialog(context, group),
                  child: const Icon(Icons.add),
                )
                : null,
      ),
    );
  }
}
