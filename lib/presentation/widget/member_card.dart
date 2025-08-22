import '../../index.dart';

class MemberCard extends StatelessWidget {
  final String? groupOwnerId;
  final Members members;
  final List<Members>? addStaffList;
  final VoidCallback? onTap;
  final bool isCurrentUserProjectOwner;
  final Function(Members)? deleteMember;
  final Function(String)? onShowMessage;

  const MemberCard({
    super.key,
    required this.members,
    this.onTap,
    this.addStaffList,
    this.isCurrentUserProjectOwner = false,
    this.deleteMember,
    this.onShowMessage,
    this.groupOwnerId,
  });

  bool get _isStaffSelected => addStaffList?.contains(members) ?? false;

  bool get _isGroupOwner => members.id == groupOwnerId;

  bool get _isProjectManager => members.role == MemberRole.owner;

  Color get _memberColor => _isGroupOwner ? const Color(0xFFFF416C) : const Color(0xFF78909C);

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = context.read<ThemeCubit>().state.isDarkMode;

    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(left: 8, right: 8, top: 8),
        child: Container(
          decoration: BoxDecoration(
            color: _isStaffSelected ? const Color(0xFFEEF2FF) : Colors.white,
            gradient: isDarkMode ? AppGradients.avatarDarkMode : AppGradients.avatarLightMode,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _isStaffSelected ? const Color(0xFF6C63FF) : Colors.black.withAlpha(5),
              width: _isStaffSelected ? 2 : 0,
            ),
            boxShadow: [BoxShadow(color: Colors.black.withAlpha(3), blurRadius: 8, offset: const Offset(0, 2))],
          ),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    _buildAvatar(),
                    const SizedBox(width: 12),
                    Expanded(child: _buildStaffInfo()),
                    // Chỉ hiển thị nút khi là project owner và không phải project manager và không phải group owner
                    if (isCurrentUserProjectOwner && !_isProjectManager && !_isGroupOwner)
                      _buildMoreOptionsButton(context),
                  ],
                ),
              ),
              Positioned(top: 0, right: 0, child: _buildRoleBadge()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMoreOptionsButton(BuildContext context) {
    return IconButton(icon: const Icon(Icons.more_vert, size: 20), onPressed: () => _showOptionsModal(context));
  }

  void _showOptionsModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder:
          (context) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.person_remove, color: Colors.red),
                  title: Text('Xóa khỏi dự án', style: GoogleFonts.poppins(color: Colors.red)),
                  onTap: () {
                    Navigator.pop(context);
                    _confirmRemoveStaff(context);
                  },
                ),
              ],
            ),
          ),
    );
  }

  void _confirmRemoveStaff(BuildContext parentContext) {
    showDialog(
      context: parentContext,
      builder:
          (dialogContext) => AlertDialog(
            title: Text('Xác nhận xóa thành viên'),
            content: RichText(
              text: TextSpan(
                style: GoogleFonts.poppins(color: Colors.black87, fontSize: 14),
                children: [
                  const TextSpan(text: 'Bạn có chắc chắn muốn xóa '),
                  TextSpan(
                    text: members.displayName,
                    style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                  ),
                  const TextSpan(text: ' khỏi dự án này?'),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text('Hủy', style: GoogleFonts.poppins()),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  deleteMember?.call(members);
                  onShowMessage?.call('Đã xóa ${members.displayName} khỏi dự án');
                },
                child: Text('Xóa', style: GoogleFonts.poppins(color: Colors.red)),
              ),
            ],
          ),
    );
  }

  Widget _buildRoleBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _memberColor,
        borderRadius: const BorderRadius.only(topRight: Radius.circular(16), bottomLeft: Radius.circular(16)),
      ),
      child: Text(
        _isGroupOwner ? 'Quản lý nhóm' : members.role.displayName,
        style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.white),
      ),
    );
  }

  Widget _buildAvatar() {
    return Container(
      width: 54,
      height: 54,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _memberColor.withAlpha(20),
        border: Border.all(color: _memberColor.withAlpha(50), width: 2),
      ),
      child:
          members.avatar?.isNotEmpty == true
              ? ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: Image.network(
                  members.avatar!,
                  fit: BoxFit.cover,
                  loadingBuilder: (ctx, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Center(
                      child: CircularProgressIndicator(
                        value:
                            loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                                : null,
                        strokeWidth: 2,
                        color: _memberColor,
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) => _buildDefaultAvatar(),
                ),
              )
              : _buildDefaultAvatar(),
    );
  }

  Widget _buildDefaultAvatar() {
    return Center(
      child: Text(
        _getInitials(members.displayName ?? ''),
        style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: _memberColor),
      ),
    );
  }

  Widget _buildStaffInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 4),
        Text(
          members.displayName ?? '',
          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Icon(Icons.email_outlined, size: 14),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                _formatEmail(members.email ?? ''),
                style: GoogleFonts.poppins(fontSize: 12),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _formatEmail(String email) {
    if (email.length <= 25) return email;

    final atIndex = email.indexOf('@');
    if (atIndex > 0) {
      final username = email.substring(0, min(atIndex, 10));
      final domain = email.substring(atIndex);
      return '$username...$domain';
    }
    return email;
  }

  String _getInitials(String name) {
    final nameParts = name.split(' ');
    if (nameParts.length > 1) {
      return '${nameParts.first[0]}${nameParts.last[0]}'.toUpperCase();
    } else if (nameParts.isNotEmpty && nameParts[0].isNotEmpty) {
      return nameParts[0][0].toUpperCase();
    }
    return '?';
  }
}
