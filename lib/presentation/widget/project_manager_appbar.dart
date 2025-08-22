import '../../../index.dart';

class ProjectManagerAppBar extends StatelessWidget implements PreferredSizeWidget {
  final GroupManager group;
  final TabController tabController;
  final Function? onEditPhase; // Thêm hàm callback để kích hoạt chế độ chỉnh sửa phase
  final int selectedPhasesCount; // Số lượng phase đã chọn
  final Function? onDeleteSelectedPhases; // Hàm xóa các phase đã chọn
  final bool isDarkTheme;
  final bool isEditMode;

  const ProjectManagerAppBar({
    super.key,
    required this.group,
    required this.tabController,
    this.onEditPhase,
    this.selectedPhasesCount = 0,
    this.onDeleteSelectedPhases,
    required this.isDarkTheme,
    required this.isEditMode,
  });

  @override
  Widget build(BuildContext context) {
    // Lấy thông tin người dùng hiện tại
    final currentUser = FirebaseAuth.instance.currentUser;
    final bool isProjectOwner = currentUser != null && currentUser.uid == group.groupOwnerId;

    // Màu gradient từ xanh biển nhạt đến tím nhạt
    return AppBar(
      elevation: 0,
      flexibleSpace: isDarkTheme ? null : Container(decoration: BoxDecoration(gradient: AppGradients.appBar)),
      centerTitle: false,
      title: Text(group.name, style: const TextStyle(overflow: TextOverflow.ellipsis, fontSize: 24), maxLines: 1),

      leading: iconBack(context, withRound: false),
      actions: [
        if (tabController.index == 0 && isEditMode == true)
          roundIcon(context, Icons.close_rounded, () {
            if (onEditPhase != null) {
              onEditPhase!();
            }
          })
        else
          roundIcon(
            context,
            Icons.qr_code_scanner_rounded,
            () {
              navigateTo(context, QrViewScreen(group: group));
            },
            withRound: false,
            size: 30,
          ),
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert_rounded),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 4,
          iconSize: 30,
          offset: const Offset(0, 8),
          onSelected: (value) {
            if (value == 'delete') {
              if (isProjectOwner) {
                context.read<GroupManagerCubit>().deleteProjectManager(group, context);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Chỉ chủ dự án mới có quyền xóa nhóm này'), backgroundColor: Colors.red),
                );
              }
            } else if (value == 'staff') {
              final ownerId = group.groupOwnerId;
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PendingRequestsScreen(groupId: group.id.toString(), groupOwnerId: ownerId, gr: group),
                ),
              );
            } else if (value == 'editPhase') {
              if (isProjectOwner) {
                if (onEditPhase != null) {
                  onEditPhase!();
                }
              } else {
                // Hiển thị thông báo nếu không phải chủ sở hữu
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Chỉ chủ dự án mới có quyền chỉnh sửa giai đoạn'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            }
          },
          itemBuilder: (BuildContext context) {
            final List<PopupMenuEntry<String>> items = [];

            if (tabController.index == 0) {
              // Luôn hiển thị tùy chọn, nhưng sẽ kiểm tra quyền khi người dùng nhấn vào
              items.add(_buildPopupMenuItem(value: 'editPhase', text: 'Xóa giai đoạn', icon: Icons.edit_outlined));
            }

            items.add(_buildPopupMenuItem(value: 'staff', text: 'Thành viên chờ duyệt', icon: Icons.group_add_sharp));

            // Chỉ hiển thị tùy chọn xóa nếu là chủ sở hữu
            // Tuy nhiên, cũng có thể luôn hiển thị nhưng kiểm tra khi nhấn
            items.add(_buildPopupMenuItem(value: 'delete', text: 'Xóa nhóm', icon: Icons.delete_outline_rounded));

            return items;
          },
        ),
      ],

      bottom: TabBar(
        controller: tabController,
        indicatorWeight: 3,
        indicatorSize: TabBarIndicatorSize.label,
        labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal, fontSize: 14),
        tabs: [
          Tab(
            icon: const Icon(Icons.timeline_rounded),
            text: 'Giai đoạn',
            iconMargin: const EdgeInsets.only(bottom: 4),
          ),
          Tab(
            icon: const Icon(Icons.people_alt_rounded),
            text: 'Thành viên',
            iconMargin: const EdgeInsets.only(bottom: 4),
          ),
          Tab(icon: const Icon(Icons.chat_bubble_rounded), text: 'Chat', iconMargin: const EdgeInsets.only(bottom: 4)),
        ],
      ),
    );
  }

  PopupMenuItem<String> _buildPopupMenuItem({required String value, required String text, required IconData? icon}) {
    return PopupMenuItem<String>(
      value: value,
      child: Row(children: [Icon(icon, color: accentColor), const SizedBox(width: 12), Text(text)]),
    );
  }

  @override
  Size get preferredSize {
    return const Size.fromHeight(80 + 48);
  }
}
