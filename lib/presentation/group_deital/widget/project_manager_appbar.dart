import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo/presentation/group_deital/widget/pending_requests_screen.dart';

import '../../../bloc/group/project_cubit.dart';
import '../../../core/utils/gradient_colors.dart';
import '../../../data/models/remote/project_manager.dart';
import '../../QR/qr_view_screen.dart';

class ProjectManagerAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  final ProjectManager group;
  final TabController tabController;
  const ProjectManagerAppBar({
    Key? key,
    required this.group,
    required this.tabController,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Màu gradient từ xanh biển nhạt đến tím nhạt

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: GradientColors.gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(
              0xFFCBB8E0,
            ).withOpacity(0.3), // Bóng với màu tím nhạt
            offset: const Offset(0, 4),
            blurRadius: 6,
          ),
        ],
      ),
      child: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent, // Trong suốt để hiện gradient
        centerTitle: false,
        title: Row(
          children: [
            Text(
              'Nhóm - ${group.name}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
                letterSpacing: 0.5,
                color: Color(0xFF293241), // Màu xanh đậm cho text
                shadows: [
                  Shadow(
                    color: Color(0xFFD6C6FF), // Hiệu ứng kim tuyến nhẹ
                    offset: Offset(1, 1),
                    blurRadius: 2,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 5),
            // Icon nhỏ kim tuyến
            Icon(
              Icons.star,
              size: 14,
              color: const Color(
                0xFFD6C6FF,
              ).withOpacity(0.8), // Kim tuyến tím nhạt
            ),
          ],
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Color(0xFF293241), // Màu xanh đậm cho icon
          ),
          onPressed: () => Navigator.of(context).pop(),
          tooltip: 'Quay lại',
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.qr_code_scanner_rounded,
              color: Color(0xFF293241), // Màu xanh đậm cho icon
            ),
            tooltip: 'Quét mã QR',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => QrViewScreen(group: group),
                ),
              );
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(
              Icons.more_vert_rounded,
              color: Color(0xFF293241), // Màu xanh đậm cho icon
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            color: const Color(0xFFF0F5FF), // Màu xanh rất nhạt cho menu
            elevation: 4,
            offset: const Offset(0, 8),
            onSelected: (value) {
              if (value == 'delete') {
                context.read<ProjectManagerCubit>().deleteProjectManager(
                  group,
                  context,
                );
              } else if (value == 'staff') {
                final ownerId = group.staffList!.first.id;

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (_) => PendingRequestsScreen(
                          projectId: group.id.toString(),
                          projectOwnerId: ownerId,
                          gr: group,
                        ),
                  ),
                );
              }
            },
            itemBuilder:
                (BuildContext context) => <PopupMenuEntry<String>>[
                  _buildPopupMenuItem(
                    value: 'delete',
                    text: 'Xóa nhóm',
                    icon: Icons.delete_outline_rounded,
                  ),
                  _buildPopupMenuItem(
                    value: 'staff',
                    text: 'Thành viên chờ duyệt',
                    icon: Icons.group_add_sharp,
                  ),
                ],
          ),
        ],
        bottom: TabBar(
          controller: tabController,
          indicatorColor: const Color(
            0xFFD6C6FF,
          ), // Indicator màu tím kim tuyến
          indicatorWeight: 3,
          indicatorSize: TabBarIndicatorSize.label,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
          unselectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.normal,
            fontSize: 14,
          ),
          labelColor: const Color(0xFF293241), // Màu chữ tab đang chọn
          unselectedLabelColor: const Color(
            0xFF5C677D,
          ), // Màu chữ tab chưa chọn
          tabs: [
            Tab(
              icon: const Icon(Icons.timeline_rounded),
              text: 'Giai đoạn',
              iconMargin: const EdgeInsets.only(bottom: 4),
            ),
            Tab(
              icon: const Icon(Icons.people_alt_rounded),
              text: 'Thành viên',
              iconMargin: const EdgeInsets.only(bottom: 4),
            ),
            Tab(
              icon: const Icon(Icons.chat_bubble_rounded),
              text: 'Chat',
              iconMargin: const EdgeInsets.only(bottom: 4),
            ),
          ],
        ),
      ),
    );
  }

  PopupMenuItem<String> _buildPopupMenuItem({
    required String value,
    required String text,
    required IconData? icon,
  }) {
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          Icon(icon, color: Color(0xFF9D8CC7)), // Icon màu tím nhạt
          const SizedBox(width: 12),
          Text(
            text,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: Color(0xFF4A4E69), // Màu tím xanh cho text
            ),
          ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize {
    return const Size.fromHeight(kToolbarHeight + 48);
  }
}
