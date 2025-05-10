import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../core/utils/colors.dart';
import '../../../../data/models/remote/staff.dart';
import '../../../../data/models/remote/task.dart';

class SummaryTab extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController descriptionController;
  final DateTime deadline;
  final TaskStatus status;
  final List<Staff> staffList;
  final Function(int) onTabChange;

  const SummaryTab({
    super.key,
    required this.nameController,
    required this.descriptionController,
    required this.deadline,
    required this.status,
    required this.staffList,
    required this.onTabChange,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF8F9FD),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          key: const ValueKey('summary_tab'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tiêu đề
            _buildHeaderSection(),
            const SizedBox(height: 20),
            // Thông tin tóm tắt
            _buildInfoSummary(),
            const SizedBox(height: 20),
            // Nhân viên được phân công
            _buildAssignedStaffSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ultraLightPurple,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.fact_check_rounded, size: 20, color: darkPurple),
              const SizedBox(width: 8),
              Text(
                'Xác nhận thông tin',
                style: GoogleFonts.montserrat(
                  color: darkPurple,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Kiểm tra lại thông tin trước khi tạo công việc',
            style: GoogleFonts.montserrat(
              color: Colors.grey.shade700,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSummary() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow(
            Icons.work_outline_rounded,
            'Tên công việc',
            nameController.text.isEmpty ? '(Chưa nhập)' : nameController.text,
            iconColor: const Color(0xFF6C63FF),
          ),
          const Divider(height: 30),
          _buildInfoRow(
            Icons.description_outlined,
            'Mô tả công việc',
            descriptionController.text.isEmpty
                ? '(Không có mô tả)'
                : descriptionController.text,
            fontSize: 14,
            iconColor: const Color(0xFF26A69A),
          ),
          const Divider(height: 30),
          Column(
            children: [
              _buildInfoRow(
                Icons.event_outlined,
                'Deadline',
                '${DateFormat('dd/MM/yyyy').format(deadline)}\n${DateFormat('HH:mm').format(deadline)}',
                iconColor: const Color(0xFF4A8AF4),
                textColor: darkPurple,
              ),
              const SizedBox(width: 16),
              _buildInfoRow(
                _getStatusIcon(status),
                'Trạng thái',
                _getStatusName(status),
                iconColor: _getStatusColor(status),
                iconBgColor: _getStatusColor(status).withOpacity(0.1),
                textColor: _getStatusColor(status),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value, {
    double fontSize = 16,
    Color? iconColor,
    Color? iconBgColor,
    Color? textColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconBgColor ?? ultraLightPurple,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 20, color: iconColor ?? primaryPurple),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.montserrat(
                  color: Colors.grey.shade600,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: GoogleFonts.montserrat(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w600,
                  color: textColor ?? Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAssignedStaffSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: ultraLightPurple,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.people_alt_outlined,
                  size: 20,
                  color: primaryPurple,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Nhân viên',
                style: GoogleFonts.montserrat(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (staffList.isNotEmpty)
                Text(
                  '${staffList.length} người',
                  style: GoogleFonts.montserrat(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (staffList.isEmpty) _buildEmptyStaffList() else _buildStaffList(),
        ],
      ),
    );
  }

  Widget _buildEmptyStaffList() {
    return Center(
      child: Column(
        children: [
          Icon(
            Icons.person_off_outlined,
            size: 40,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 12),
          Text(
            'Chưa có nhân viên nào được phân công',
            style: GoogleFonts.montserrat(color: Colors.grey.shade600),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed:
                () => {
                  onTabChange(0),
                  print('object'),
                }, // Chuyển đến tab Employee
            icon: Icon(
              Icons.person_add_rounded,
              size: 18,
              color: primaryPurple,
            ),
            label: Text(
              'Phân công ngay',
              style: GoogleFonts.montserrat(
                color: primaryPurple,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStaffList() {
    return Column(
      children: [
        if (staffList.length <= 5)
          // Nếu ít nhân viên, hiển thị dạng danh sách
          ...staffList.map(_buildStaffListItem).toList()
        else
          // Nếu nhiều nhân viên, hiển thị dạng grid
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: staffList.map(_buildStaffChip).toList(),
          ),
        const SizedBox(height: 8),
        if (staffList.length > 3)
          TextButton.icon(
            onPressed: () => onTabChange(1),
            icon: Icon(Icons.edit, size: 16, color: primaryPurple),
            label: Text(
              'Chỉnh sửa danh sách',
              style: GoogleFonts.montserrat(
                color: primaryPurple,
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildStaffListItem(Staff staff) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          _buildStaffAvatar(staff),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  staff.name,
                  style: GoogleFonts.montserrat(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  staff.email,
                  style: GoogleFonts.montserrat(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _getRoleColor(staff.role).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              staff.role.displayName,
              style: GoogleFonts.montserrat(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: _getRoleColor(staff.role),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStaffChip(Staff staff) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: ultraLightPurple,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: lightPurple, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildStaffAvatar(staff, radius: 12),
          const SizedBox(width: 8),
          Text(
            staff.name,
            style: GoogleFonts.montserrat(
              color: darkPurple,
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStaffAvatar(Staff staff, {double radius = 16}) {
    if (staff.avatarUrl != null && staff.avatarUrl!.isNotEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: _getRoleColor(staff.role).withOpacity(0.2),
        backgroundImage: NetworkImage(staff.avatarUrl!),
        onBackgroundImageError:
            (exception, stackTrace) => _buildInitialsAvatar(staff, radius),
      );
    } else {
      return _buildInitialsAvatar(staff, radius);
    }
  }

  Widget _buildInitialsAvatar(Staff staff, double radius) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: _getRoleColor(staff.role).withOpacity(0.2),
      child: Text(
        _getInitials(staff.name),
        style: GoogleFonts.montserrat(
          fontSize: radius * 0.75,
          fontWeight: FontWeight.w600,
          color: _getRoleColor(staff.role),
        ),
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

  IconData _getStatusIcon(TaskStatus status) {
    switch (status) {
      case TaskStatus.notStarted:
        return Icons.pending_rounded;
      case TaskStatus.inProgress:
        return Icons.timelapse_rounded;
      case TaskStatus.completed:
        return Icons.check_circle_rounded;
      default:
        return Icons.help_outline_rounded;
    }
  }

  Color _getStatusColor(TaskStatus status) {
    switch (status) {
      case TaskStatus.notStarted:
        return const Color(0xFF9E9E9E);
      case TaskStatus.inProgress:
        return const Color(0xFF4A8AF4);
      case TaskStatus.completed:
        return const Color(0xFF66BB6A);
      default:
        return Colors.grey;
    }
  }

  String _getStatusName(TaskStatus status) {
    switch (status) {
      case TaskStatus.notStarted:
        return "Chưa bắt đầu";
      case TaskStatus.inProgress:
        return "Đang tiến hành";
      case TaskStatus.completed:
        return "Hoàn thành";
      default:
        return "Không xác định";
    }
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
