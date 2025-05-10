import '/index.dart';

class StaffCard extends StatelessWidget {
  final Staff staff;
  final List<Staff>? addStaffList;
  final VoidCallback? onTap;

  const StaffCard({
    super.key,
    required this.staff,
    this.onTap,
    this.addStaffList,
  });

  // Hàm kiểm tra xem staff có trong addStaffList không
  bool _isStaffSelected() {
    return addStaffList != null && addStaffList!.contains(staff);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
        decoration: BoxDecoration(
          color: _isStaffSelected() ? const Color(0xFFEEF2FF) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color:
                _isStaffSelected()
                    ? const Color(0xFF6C63FF)
                    : Colors.black.withOpacity(0.05),
            width: _isStaffSelected() ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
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
                ],
              ),
            ),
            Positioned(top: 0, right: 0, child: _buildRoleBadge()),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: _getRoleColor(staff.role),
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(16),
          bottomLeft: Radius.circular(12),
        ),
      ),
      child: Text(
        staff.role.displayName,
        style: GoogleFonts.poppins(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    return Container(
      width: 54,
      height: 54,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _getRoleColor(staff.role).withOpacity(0.2),
        border: Border.all(
          color: _getRoleColor(staff.role).withOpacity(0.5),
          width: 2,
        ),
      ),
      child:
          staff.avatarUrl != null && staff.avatarUrl!.isNotEmpty
              ? ClipRRect(
                borderRadius: BorderRadius.circular(26),
                child: Image.network(
                  staff.avatarUrl!,
                  fit: BoxFit.cover,
                  loadingBuilder: (ctx, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Center(
                      child: CircularProgressIndicator(
                        value:
                            loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                                : null,
                        strokeWidth: 2,
                        color: _getRoleColor(staff.role),
                      ),
                    );
                  },
                  errorBuilder:
                      (context, error, stackTrace) => _buildDefaultAvatar(),
                ),
              )
              : _buildDefaultAvatar(),
    );
  }

  Widget _buildDefaultAvatar() {
    return Center(
      child: Text(
        _getInitials(staff.name),
        style: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: _getRoleColor(staff.role),
        ),
      ),
    );
  }

  Widget _buildStaffInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 4),
        Text(
          staff.name,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Icon(Icons.email_outlined, size: 14, color: Colors.black45),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                _formatEmail(staff.email),
                style: GoogleFonts.poppins(fontSize: 12, color: Colors.black54),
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
    // Rút gọn email nếu quá dài
    if (email.length > 25) {
      final atIndex = email.indexOf('@');
      if (atIndex > 0) {
        final username = email.substring(0, min(atIndex, 10));
        final domain = email.substring(atIndex);
        return '$username...$domain';
      }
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

  Color _getRoleColor(StaffRole role) {
    switch (role) {
      case StaffRole.projectManager:
        return const Color(0xFF6C63FF); // Tím đậm
      case StaffRole.teamLead:
        return const Color(0xFF26A69A); // Xanh lá đậm
      case StaffRole.teamMember:
        return const Color(0xFF78909C); // Xám xanh
    }
  }
}
