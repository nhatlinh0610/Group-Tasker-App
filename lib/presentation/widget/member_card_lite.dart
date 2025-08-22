import '../../index.dart';

class StaffCardLite extends StatelessWidget {
  final String? groupOwnerId;
  final Members members;
  final List<Members>? addStaffList;
  final VoidCallback? onTap;
  final bool showSelection;

  const StaffCardLite({
    super.key,
    required this.members,
    this.onTap,
    this.addStaffList,
    this.showSelection = true,
    this.groupOwnerId,
  });

  bool get _isStaffSelected => showSelection && addStaffList?.contains(members) == true;

  bool get _isOwner => members.id == groupOwnerId;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
        decoration: BoxDecoration(
          color: _isStaffSelected ? const Color(0xFFEEF2FF) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _isStaffSelected ? const Color(0xFF6C63FF) : Colors.black.withAlpha(5),
            width: _isStaffSelected ? 1.5 : 1,
          ),
          boxShadow: [BoxShadow(color: Colors.black.withAlpha(2), blurRadius: 4, offset: const Offset(0, 1))],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [_buildAvatar(), const SizedBox(width: 8), Expanded(child: _buildStaffNameWithRole())],
        ),
      ),
    );
  }

  Widget _buildStaffNameWithRole() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Flexible(
          child: Text(
            members.displayName ?? '',
            style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 6),
        _buildRoleBadge(),
      ],
    );
  }

  Widget _buildRoleBadge() {
    final roleColor = _getRoleColor();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: roleColor.withAlpha(20),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: roleColor.withAlpha(30), width: 1),
      ),
      child: Text(
        _getRoleShortName(),
        style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w600, color: roleColor),
      ),
    );
  }

  Widget _buildAvatar() {
    final roleColor = _getRoleColor();
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(shape: BoxShape.circle, color: roleColor.withAlpha(20)),
      child:
          members.avatar?.isNotEmpty == true
              ? ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  members.avatar!,
                  fit: BoxFit.cover,
                  width: 32,
                  height: 32,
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
        style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: _getRoleColor()),
      ),
    );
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

  Color _getRoleColor() {
    if (_isOwner) {
      return const Color(0xFFFF416C);
    } else {
      return const Color(0xFF78909C);
    }
  }

  String _getRoleShortName() {
    if (_isOwner) {
      return 'PM';
    } else {
      return 'TM';
    }
  }
}
