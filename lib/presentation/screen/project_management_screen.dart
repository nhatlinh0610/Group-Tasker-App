import '/index.dart';

class ProjectManagerScreen extends StatefulWidget {
  const ProjectManagerScreen({super.key});

  @override
  ProjectManagerScreenState createState() => ProjectManagerScreenState();
}

class ProjectManagerScreenState extends State<ProjectManagerScreen> {
  final viewModel = GroupManagementViewmodel();
  final double borderRadius = 24.0;
  final TextEditingController textController = TextEditingController();
  final int maxLength = 15;
  final bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      viewModel.checkAuthentication(context);
    });
  }

  void loadProjectList() async {
    await context.read<GroupManagerCubit>().loadGroupList(keepAlive: true);
  }

  // Hàm xử lý khi pull to refresh
  Future<void> _onRefresh() async {
    try {
      await context.read<GroupManagerCubit>().loadGroupList(keepAlive: false);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Không thể tải lại danh sách nhóm')));
      }
    }
  }

  @override
  void dispose() {
    textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Quản lý nhóm'),
        flexibleSpace:
            context.read<ThemeCubit>().state.isDarkMode
                ? null
                : Container(decoration: BoxDecoration(gradient: AppGradients.appBar)),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.qr_code_scanner),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => QrScanScreen()));
            },
          ),
          IconButton(
            icon: Icon(Icons.info_outline),
            onPressed: () {
              showDialog(
                context: context,
                builder:
                    (context) => AlertDialog(
                      title: Text('Thông tin', style: TextStyle(fontWeight: FontWeight.bold)),
                      content: Text('Quản lý các nhóm của bạn'),
                      actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text('Đóng'))],
                    ),
              );
            },
          ),
        ],
      ),
      body:
          viewModel.currentUser == null
              ? BuildLoginRequiredState()
              : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: BlocBuilder<GroupManagerCubit, GroupManagerState>(
                      builder: (context, state) {
                        if (state is GroupManagerLoading) {
                          return Center(child: CircularProgressIndicator());
                        }
                        if (state is GroupManagerError) {
                          return RefreshIndicator(
                            onRefresh: _onRefresh,
                            child: ListView(
                              physics: AlwaysScrollableScrollPhysics(),
                              children: [
                                SizedBox(
                                  height: MediaQuery.of(context).size.height * 0.6,
                                  child: Center(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.error_outline, size: 64, color: Colors.red),
                                        SizedBox(height: 16),
                                        Text('Lỗi: ${state.message}'),
                                        SizedBox(height: 16),
                                        ElevatedButton(onPressed: _onRefresh, child: Text('Thử lại')),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }
                        if (state is GroupManagerLoaded) {
                          final groupMembers = state.groupManager;

                          if (groupMembers.isEmpty) {
                            return RefreshIndicator(
                              onRefresh: _onRefresh,
                              child: ListView(
                                physics: AlwaysScrollableScrollPhysics(),
                                children: [
                                  SizedBox(
                                    height: MediaQuery.of(context).size.height * 0.6,
                                    child: BuildEmptyState(icon: Icons.group, title: "nhóm"),
                                  ),
                                ],
                              ),
                            );
                          }

                          return RefreshIndicator(
                            onRefresh: _onRefresh,
                            child: ListView.builder(
                              physics: AlwaysScrollableScrollPhysics(),
                              itemCount: groupMembers.length,
                              itemBuilder: (context, index) {
                                final group = groupMembers[index];
                                final String name = 'Nhóm - ${group.name}';
                                return Card(
                                  margin: const EdgeInsets.only(left: 8, right: 8, top: 8),
                                  elevation: 2,
                                  color: Colors.transparent,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  clipBehavior: Clip.antiAlias,
                                  child: BuildItemList(
                                    title: name,
                                    key: ValueKey(group.id),
                                    index: index,
                                    dateTime: group.createdAt,
                                    onToggle: () async {
                                      final state = context.read<GroupManagerCubit>().state;
                                      if (state is! GroupManagerLoading) {
                                        context.read<GroupManagerCubit>().readProjectManagerDetail(groupId: group.id!);
                                        navigateTo(
                                          function: () => loadProjectList(),
                                          context,
                                          GroupManagerDetail(groupId: group.id!),
                                        );
                                      } else {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(SnackBar(content: Text("Đang tải dữ liệu, vui lòng đợi")));
                                      }
                                    },
                                    borderRadius: BorderRadius.all(Radius.circular(16)),
                                  ),
                                );
                              },
                            ),
                          );
                        }
                        return RefreshIndicator(
                          onRefresh: _onRefresh,
                          child: ListView(
                            physics: AlwaysScrollableScrollPhysics(),
                            children: [
                              SizedBox(
                                height: MediaQuery.of(context).size.height * 0.6,
                                child: BuildEmptyState(icon: Icons.group, title: "Nhóm"),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
      floatingActionButton:
          viewModel.currentUser != null
              ? FloatingActionButton.extended(
                onPressed:
                    _isLoading
                        ? null
                        : () => viewModel.showProjectManagerCreationDialog(
                          context: context,
                          textController: textController,
                        ),
                icon:
                    _isLoading
                        ? SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                        : Icon(Icons.add),
                label: Text('Thêm nhóm'),
                elevation: 4,
              )
              : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}
