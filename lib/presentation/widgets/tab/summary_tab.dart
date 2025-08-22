import 'package:intl/intl.dart';

import '../../../../index.dart';

class SummaryTab extends StatefulWidget {
  final TextEditingController descriptionController;
  final ValueNotifier<DateTime> deadlineNotifier;

  final TaskStatus status;
  final List<Members> staffList;
  final Function(int) onTabChange;
  const SummaryTab({
    super.key,
    required this.descriptionController,
    required this.status,
    required this.staffList,
    required this.onTabChange,
    required this.deadlineNotifier,
  });

  @override
  State<SummaryTab> createState() => _SummaryTabState();
}

class _SummaryTabState extends State<SummaryTab> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Icon(Icons.fact_check_rounded, size: 20, color: Colors.white),
              const SizedBox(width: 8),
              Text(
                'Xác nhận thông tin',
                style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Thông tin cơ bản
          _buildInfoCard(),
          const SizedBox(height: 20),

          // Danh sách nhân viên
          _buildStaffCard(),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.black12, borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          _buildInfoRow(
            Icons.description_outlined,
            'Mô tả',
            widget.descriptionController.text.isEmpty ? '(Không có mô tả)' : widget.descriptionController.text,
          ),
          const Divider(height: 24),
          ValueListenableBuilder<DateTime>(
            valueListenable: widget.deadlineNotifier,
            builder: (context, deadline, child) {
              return _buildInfoRow(Icons.event_outlined, 'Deadline', DateFormat('HH:mm - dd/MM/yyyy').format(deadline));
            },
          ),
          const Divider(height: 24),
          _buildInfoRow(_getStatusIcon(), 'Trạng thái', _getStatusName(), iconColor: _getStatusColor()),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, {Color? iconColor}) {
    return Row(
      children: [
        Icon(icon, size: 20, color: iconColor ?? Colors.white70),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500)),
              Text(
                value,
                style: GoogleFonts.montserrat(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStaffCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.black12, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.people_alt_outlined, size: 20, color: Colors.white70),
              const SizedBox(width: 12),
              Text(
                'Thành viên: ${widget.staffList.length}',
                style: GoogleFonts.montserrat(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (widget.staffList.isEmpty)
            Center(
              child: Column(
                children: [
                  Icon(Icons.person_add_rounded, size: 48, color: Colors.white30),
                  const SizedBox(height: 8),
                  Text('Chưa có nhân viên', style: GoogleFonts.montserrat(color: Colors.white54)),
                ],
              ),
            )
          else
            Column(
              children: [
                ...widget.staffList
                    .take(3)
                    .map(
                      (staff) => Padding(padding: const EdgeInsets.only(bottom: 8), child: MemberCard(members: staff)),
                    ),
                if (widget.staffList.length > 3)
                  TextButton.icon(
                    onPressed: () => widget.onTabChange(1),
                    icon: Icon(Icons.edit, size: 16, color: primaryPurple),
                    label: Text(
                      'Xem tất cả (${widget.staffList.length})',
                      style: GoogleFonts.montserrat(color: primaryPurple, fontWeight: FontWeight.w500),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  // Helper methods
  IconData _getStatusIcon() {
    return widget.status == TaskStatus.completed ? Icons.check_circle_rounded : Icons.timelapse_rounded;
  }

  Color _getStatusColor() {
    return widget.status == TaskStatus.completed ? const Color(0xFF66BB6A) : const Color(0xFF4A8AF4);
  }

  String _getStatusName() {
    return widget.status == TaskStatus.completed ? "Hoàn thành" : "Đang tiến hành";
  }
}
