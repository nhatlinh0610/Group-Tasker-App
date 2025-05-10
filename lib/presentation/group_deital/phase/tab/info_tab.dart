import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../data/models/remote/task.dart';

class InfoTab extends StatefulWidget {
  final TextEditingController nameController;
  final TextEditingController descriptionController;
  final DateTime deadline;
  final TaskStatus status;
  final Function(DateTime) onDeadlineChanged;
  final Function(TaskStatus) onStatusChanged;

  const InfoTab({
    super.key,
    required this.nameController,
    required this.descriptionController,
    required this.deadline,
    required this.status,
    required this.onDeadlineChanged,
    required this.onStatusChanged,
  });

  @override
  State<InfoTab> createState() => _InfoTabState();
}

class _InfoTabState extends State<InfoTab> {
  late DateTime _deadline;
  late TaskStatus _status;

  @override
  void initState() {
    super.initState();
    _deadline = widget.deadline;
    _status = widget.status;
  }

  @override
  void didUpdateWidget(InfoTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Cập nhật trạng thái nếu dữ liệu từ widget cha thay đổi
    if (widget.deadline != oldWidget.deadline) {
      setState(() {
        _deadline = widget.deadline;
      });
    }

    if (widget.status != oldWidget.status) {
      setState(() {
        _status = widget.status;
      });
    }
  }

  void _onSelectDate(DateTime selectedDate) async {
    // Mở date picker và cho phép người dùng chọn ngày mới
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _deadline,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (pickedDate != null) {
      // Mở time picker và cho phép người dùng chọn giờ
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_deadline),
      );

      if (pickedTime != null) {
        final newDateTime = DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          pickedTime.hour,
          pickedTime.minute,
        );

        setState(() {
          _deadline = newDateTime;
        });

        // Thông báo cho widget cha về sự thay đổi
        widget.onDeadlineChanged(newDateTime);
      }
    }
  }

  void _onStatusChanged(TaskStatus? newStatus) {
    if (newStatus != null && newStatus != _status) {
      setState(() {
        _status = newStatus;
      });

      // Thông báo cho widget cha về sự thay đổi
      widget.onStatusChanged(newStatus);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF8F9FD),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Column(
            key: const ValueKey('info_tab'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTaskNameField(),
              const SizedBox(height: 28),
              _buildDescriptionField(),
              const SizedBox(height: 28),
              _buildDeadlineAndStatusRow(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTaskNameField() {
    return FormField(
      title: "Tên công việc",
      icon: Icons.assignment_rounded,
      iconColor: const Color(0xFF6C63FF),
      child: InputField(
        controller: widget.nameController,
        hintText: "Nhập tên công việc",
        validator:
            (value) =>
                value?.isEmpty ?? true ? 'Vui lòng nhập tên công việc' : null,
      ),
    );
  }

  Widget _buildDescriptionField() {
    return FormField(
      title: "Mô tả công việc",
      icon: Icons.description_rounded,
      iconColor: const Color(0xFF26A69A),
      child: InputField(
        controller: widget.descriptionController,
        hintText: "Mô tả chi tiết về công việc...",
        maxLines: 4,
      ),
    );
  }

  Widget _buildDeadlineAndStatusRow(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FormField(
          title: "Thời hạn",
          icon: Icons.event_rounded,
          iconColor: const Color(0xFF4A8AF4),
          child: DeadlineSelector(
            deadline: _deadline,
            onTap: () => _onSelectDate(_deadline),
          ),
        ),
        const SizedBox(height: 20),
        FormField(
          title: "Trạng thái",
          icon: _getStatusIcon(_status),
          iconColor: _getStatusColor(_status),
          child: StatusDropdown(
            currentStatus: _status,
            onChanged: _onStatusChanged,
          ),
        ),
      ],
    );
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
}

// Các widget khác giữ nguyên như cũ
class FormField extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color iconColor;
  final Widget child;

  const FormField({
    super.key,
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: iconColor),
            const SizedBox(width: 8),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 14.0,
                fontWeight: FontWeight.w600,
                color: Colors.black.withOpacity(0.75),
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: child,
          ),
        ),
      ],
    );
  }
}

class InputField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final int maxLines;
  final String? Function(String?)? validator;
  final IconData? prefixIcon;

  const InputField({
    super.key,
    required this.controller,
    required this.hintText,
    this.maxLines = 1,
    this.validator,
    this.prefixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      minLines: maxLines > 1 ? 3 : 1,
      validator: validator,
      style: GoogleFonts.poppins(
        fontSize: 15.0,
        fontWeight: FontWeight.w500,
        color: Colors.black87,
        height: 1.5,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon:
            prefixIcon != null
                ? Icon(prefixIcon, color: Colors.blueAccent)
                : null,
        hintStyle: GoogleFonts.poppins(
          color: Colors.black38,
          fontSize: 14.0,
          fontWeight: FontWeight.w400,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
        filled: true,
        fillColor: Colors.white,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.black12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.blueAccent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.redAccent),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.red, width: 1.5),
        ),
      ),
    );
  }
}

class DeadlineSelector extends StatelessWidget {
  final DateTime deadline;
  final VoidCallback onTap;

  const DeadlineSelector({
    super.key,
    required this.deadline,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              DateFormat('dd MMM yyyy').format(deadline),
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 15.0,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(
                  Icons.access_time_rounded,
                  size: 14,
                  color: Colors.black54,
                ),
                const SizedBox(width: 4),
                Text(
                  DateFormat('HH:mm').format(deadline),
                  style: GoogleFonts.poppins(
                    fontSize: 13.0,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class StatusDropdown extends StatelessWidget {
  final TaskStatus currentStatus;
  final Function(TaskStatus?) onChanged;

  const StatusDropdown({
    super.key,
    required this.currentStatus,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonHideUnderline(
      child: ButtonTheme(
        alignedDropdown: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: DropdownButton<TaskStatus>(
            value: currentStatus,
            isExpanded: true,
            icon: const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: Colors.black45,
              size: 22,
            ),
            dropdownColor: Colors.white,
            borderRadius: BorderRadius.circular(16),
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
            items:
                TaskStatus.values.map((TaskStatus status) {
                  return DropdownMenuItem<TaskStatus>(
                    value: status,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: _getStatusColor(status),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            _getStatusName(status),
                            style: GoogleFonts.poppins(
                              fontSize: 14.0,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
            onChanged: onChanged,
          ),
        ),
      ),
    );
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
}
